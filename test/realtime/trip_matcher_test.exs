defmodule Realtime.TripMatcherTest do
  use Orbit.DataCase, async: true

  import Orbit.Factory
  import Test.Support.Helpers

  alias Orbit.Ocs.Trip
  alias Orbit.Vehicle
  alias Realtime.Data.TripUpdate
  alias Realtime.Data.VehiclePosition
  alias Realtime.TripMatcher

  describe "OCS" do
    @test_datetime DateTime.from_iso8601("2025-07-02T20:48:00Z") |> elem(1)
    @test_datetime_plus_1m DateTime.from_iso8601("2025-07-02T20:49:00Z") |> elem(1)

    test "matches a VehiclePosition to an OCS trip on vehicle_id (train_uid) with latest assigned_at" do
      assert [
               %Vehicle{
                 ocs_trips: %{
                   current: %Trip{
                     train_uid: "5483E6C7",
                     uid: "1234FFAC"
                   },
                   next: []
                 },
                 position: %VehiclePosition{
                   vehicle_id: "R-5483E6C7",
                   trip_id: "69349212"
                 }
               }
             ] =
               Realtime.TripMatcher.match_trips(
                 [
                   %VehiclePosition{
                     vehicle_id: "R-5483E6C7",
                     trip_id: "69349212"
                   }
                 ],
                 [],
                 [
                   %Trip{
                     train_uid: "5483E6C7",
                     assigned_at: @test_datetime,
                     uid: "1234FFAB"
                   },
                   %Trip{
                     train_uid: "5483E6C7",
                     assigned_at: @test_datetime_plus_1m,
                     uid: "1234FFAC"
                   },
                   %Trip{
                     train_uid: "OTHER_TRAIN_UID",
                     uid: "1234FFAE"
                   }
                 ],
                 %{}
               )
    end

    test "finds chain of next OCS trips by following current trip's next_uid" do
      assert [
               %Vehicle{
                 position: %VehiclePosition{},
                 ocs_trips: %{
                   current: %Trip{
                     train_uid: "5483E6C7",
                     uid: "1234FFAC"
                   },
                   next: [
                     %Trip{
                       uid: "1234FFAD"
                     },
                     %Trip{
                       uid: "1234FFAE"
                     }
                   ]
                 }
               }
             ] =
               Realtime.TripMatcher.match_trips(
                 [
                   %VehiclePosition{
                     vehicle_id: "R-5483E6C7",
                     trip_id: "69349212"
                   }
                 ],
                 [],
                 [
                   %Trip{
                     train_uid: "5483E6C7",
                     assigned_at: @test_datetime,
                     uid: "1234FFAC",
                     next_uid: "1234FFAD"
                   },
                   %Trip{
                     uid: "1234FFAE"
                   },
                   %Trip{
                     uid: "1234FFAD",
                     next_uid: "1234FFAE"
                   }
                 ],
                 %{}
               )
    end

    test "ends next trip chain if other vehicle is assigned" do
      assert [
               %Vehicle{
                 position: %VehiclePosition{},
                 ocs_trips: %{
                   current: %Trip{
                     train_uid: "5483E6C7",
                     uid: "1234FFAC"
                   },
                   next: [
                     %Trip{
                       uid: "1234FFAD"
                     }
                   ]
                 }
               }
             ] =
               Realtime.TripMatcher.match_trips(
                 [
                   %VehiclePosition{
                     vehicle_id: "R-5483E6C7",
                     trip_id: "69349212"
                   }
                 ],
                 [],
                 [
                   %Trip{
                     train_uid: "5483E6C7",
                     assigned_at: @test_datetime,
                     uid: "1234FFAC",
                     next_uid: "1234FFAD"
                   },
                   %Trip{
                     train_uid: "OTHER_VEHICLE_ID",
                     uid: "1234FFAE"
                   },
                   %Trip{
                     uid: "1234FFAD",
                     next_uid: "1234FFAE"
                   }
                 ],
                 %{}
               )
    end

    test "ends next trip chain if a trip is missing" do
      assert [
               %Vehicle{
                 position: %VehiclePosition{},
                 ocs_trips: %{
                   current: %Trip{
                     train_uid: "5483E6C7",
                     uid: "1234FFAC"
                   },
                   next: [
                     %Trip{
                       uid: "1234FFAD"
                     }
                   ]
                 }
               }
             ] =
               Realtime.TripMatcher.match_trips(
                 [
                   %VehiclePosition{
                     vehicle_id: "R-5483E6C7",
                     trip_id: "69349212"
                   }
                 ],
                 [],
                 [
                   %Trip{
                     train_uid: "5483E6C7",
                     assigned_at: @test_datetime,
                     uid: "1234FFAC",
                     next_uid: "1234FFAD"
                   },
                   %Trip{
                     uid: "1234FFAD",
                     next_uid: "1234FFAE"
                   }
                 ],
                 %{}
               )
    end
  end

  @tag timeout: 1000
  test "avoids infinite recursion if OCS creates a loop in the schedule" do
    # Test for loop of length > 1
    log =
      capture_log do
        assert [
                 %Vehicle{
                   position: %VehiclePosition{},
                   ocs_trips: %{
                     current: %Trip{
                       train_uid: "5483E6C7",
                       uid: "1234FFAC"
                     },
                     next: [
                       %Trip{
                         uid: "1234FFAD"
                       },
                       %Trip{
                         uid: "1234FFAE"
                       }
                     ]
                   }
                 }
               ] =
                 Realtime.TripMatcher.match_trips(
                   [
                     %VehiclePosition{
                       vehicle_id: "R-5483E6C7",
                       trip_id: "69349212"
                     }
                   ],
                   [],
                   [
                     %Trip{
                       train_uid: "5483E6C7",
                       assigned_at: @test_datetime,
                       uid: "1234FFAC",
                       next_uid: "1234FFAD"
                     },
                     %Trip{
                       uid: "1234FFAE",
                       # Loop back to current trip
                       next_uid: "1234FFAC"
                     },
                     %Trip{
                       uid: "1234FFAD",
                       next_uid: "1234FFAE"
                     }
                   ],
                   %{}
                 )
      end

    # Check that it logs a complaint about the loop
    assert Enum.any?(log, fn line ->
             line ==
               ~S([warning] Realtime.TripMatcher ocs_trip_loop_detected trip_uid=1234FFAC next_uids=[1234FFAD, 1234FFAE])
           end)

    # Test for loop of length 1
    log =
      capture_log do
        assert [
                 %Vehicle{
                   position: %VehiclePosition{},
                   ocs_trips: %{
                     current: %Trip{
                       train_uid: "5483E6C7",
                       uid: "1234FFAC"
                     },
                     next: []
                   }
                 }
               ] =
                 Realtime.TripMatcher.match_trips(
                   [
                     %VehiclePosition{
                       vehicle_id: "R-5483E6C7",
                       trip_id: "69349212"
                     }
                   ],
                   [],
                   [
                     %Trip{
                       train_uid: "5483E6C7",
                       assigned_at: @test_datetime,
                       uid: "1234FFAC",
                       # Trip refers to itself as "next"
                       next_uid: "1234FFAC"
                     }
                   ],
                   %{}
                 )
      end

    # Check that it logs a complaint about the loop
    assert Enum.any?(log, fn line ->
             line ==
               ~S([warning] Realtime.TripMatcher ocs_trip_loop_detected trip_uid=1234FFAC next_uids=[])
           end)
  end

  test "matches a VehiclePosition to a TripUpdate on trip_id" do
    assert [
             %Vehicle{
               trip_update: %{
                 trip_id: "69349212"
               },
               position: %VehiclePosition{
                 vehicle_id: "R-5483E6C7",
                 trip_id: "69349212"
               }
             }
           ] =
             Realtime.TripMatcher.match_trips(
               [
                 %VehiclePosition{
                   vehicle_id: "R-5483E6C7",
                   trip_id: "69349212"
                 }
               ],
               [
                 %TripUpdate{
                   route_id: "Red",
                   vehicle_id: "SOME_VEHICLE_ID",
                   trip_id: "69349212"
                 }
               ],
               [],
               %{}
             )
  end

  describe "statistics" do
    test "everything present" do
      assert %{
               missing_current_actual_departure_time: [],
               missing_current_arrival_station: [],
               missing_current_departure_station: [],
               missing_current_estimated_arrival_time: [],
               missing_current_scheduled_arrival_time: [],
               missing_current_scheduled_departure_time: [],
               missing_next_arrival_station: [],
               missing_next_departure_station: [],
               missing_next_scheduled_arrival_time: [],
               missing_next_scheduled_departure_time: [],
               large_delta_between_scheduled_actual_departures: [],
               total: 1
             } ==
               TripMatcher.statistics([
                 build(:vehicle,
                   ocs_trips: %{
                     current:
                       build(
                         :ocs_trip,
                         departed: true,
                         actual_departure: ~U[2026-08-21 12:00:00Z],
                         scheduled_departure: ~U[2026-08-21 11:30:00Z]
                       ),
                     next: [
                       build(:ocs_trip)
                     ],
                     past: []
                   },
                   position: %VehiclePosition{
                     vehicle_id: "VEHICLE_ID"
                   }
                 )
               ])
    end

    test "everything present (with explicitly unset next trip)" do
      assert %{
               missing_current_actual_departure_time: [],
               missing_current_arrival_station: [],
               missing_current_departure_station: [],
               missing_current_estimated_arrival_time: [],
               missing_current_scheduled_arrival_time: [],
               missing_current_scheduled_departure_time: [],
               missing_next_arrival_station: [],
               missing_next_departure_station: [],
               missing_next_scheduled_arrival_time: [],
               missing_next_scheduled_departure_time: [],
               large_delta_between_scheduled_actual_departures: [],
               total: 1
             } ==
               TripMatcher.statistics([
                 build(:vehicle,
                   ocs_trips: %{
                     current:
                       build(
                         :ocs_trip,
                         next_uid: nil,
                         departed: true,
                         actual_departure: ~U[2026-08-21 12:00:00Z],
                         scheduled_departure: ~U[2026-08-21 11:30:00Z]
                       ),
                     next: [],
                     past: []
                   },
                   position: %VehiclePosition{
                     vehicle_id: "VEHICLE_ID"
                   }
                 )
               ])
    end

    test "everything missing" do
      assert %{
               missing_current_actual_departure_time: ["VEHICLE_ID"],
               missing_current_arrival_station: ["VEHICLE_ID"],
               missing_current_departure_station: ["VEHICLE_ID"],
               missing_current_estimated_arrival_time: ["VEHICLE_ID"],
               missing_current_scheduled_arrival_time: ["VEHICLE_ID"],
               missing_current_scheduled_departure_time: ["VEHICLE_ID"],
               missing_next_arrival_station: ["VEHICLE_ID"],
               missing_next_departure_station: ["VEHICLE_ID"],
               missing_next_scheduled_arrival_time: ["VEHICLE_ID"],
               missing_next_scheduled_departure_time: ["VEHICLE_ID"],
               large_delta_between_scheduled_actual_departures: [],
               total: 1
             } ==
               TripMatcher.statistics([
                 %Vehicle{
                   ocs_trips: %{
                     current: nil,
                     next: [],
                     past: []
                   },
                   position: %VehiclePosition{
                     vehicle_id: "VEHICLE_ID"
                   }
                 }
               ])
    end

    test "next trip missing" do
      assert %{
               missing_current_actual_departure_time: [],
               missing_current_arrival_station: [],
               missing_current_departure_station: [],
               missing_current_estimated_arrival_time: [],
               missing_current_scheduled_arrival_time: [],
               missing_current_scheduled_departure_time: [],
               missing_next_arrival_station: ["VEHICLE_ID"],
               missing_next_departure_station: ["VEHICLE_ID"],
               missing_next_scheduled_arrival_time: ["VEHICLE_ID"],
               missing_next_scheduled_departure_time: ["VEHICLE_ID"],
               large_delta_between_scheduled_actual_departures: [],
               total: 1
             } ==
               TripMatcher.statistics([
                 build(:vehicle,
                   ocs_trips: %{
                     current:
                       build(:ocs_trip,
                         next_uid: "23456789",
                         departed: true,
                         actual_departure: ~U[2026-08-21 12:00:00Z],
                         scheduled_departure: ~U[2026-08-21 11:30:00Z]
                       ),
                     next: [],
                     past: []
                   },
                   position: %VehiclePosition{
                     vehicle_id: "VEHICLE_ID"
                   }
                 )
               ])
    end

    test "missing_current_departure_station" do
      assert %{
               missing_current_departure_station: []
             } =
               TripMatcher.statistics([
                 %Vehicle{
                   trip_update: build(:trip_update),
                   position: build(:vehicle_position),
                   ocs_trips: %{
                     current:
                       build(
                         :ocs_trip,
                         origin_station: "place-asmnl"
                       ),
                     next: [],
                     past: []
                   }
                 }
               ])
    end

    test "missing_current_scheduled_departure_time" do
      assert %{
               missing_current_scheduled_departure_time: []
             } =
               TripMatcher.statistics([
                 %Vehicle{
                   trip_update: build(:trip_update),
                   position: build(:vehicle_position),
                   ocs_trips: %{
                     current:
                       build(
                         :ocs_trip,
                         scheduled_departure: ~U[2025-06-06 12:00:00Z]
                       ),
                     next: [],
                     past: []
                   }
                 }
               ])
    end

    test "missing_current_actual_departure_time (logged for departed trip)" do
      assert %{
               missing_current_actual_departure_time: ["R-547210A7"]
             } =
               TripMatcher.statistics([
                 %Vehicle{
                   trip_update: build(:trip_update),
                   position: build(:vehicle_position),
                   ocs_trips: %{
                     current:
                       build(
                         :ocs_trip,
                         departed: true
                       ),
                     next: [],
                     past: []
                   }
                 }
               ])
    end

    test "missing_current_actual_departure_time (not logged if trip has not departed)" do
      assert %{
               missing_current_actual_departure_time: []
             } =
               TripMatcher.statistics([
                 %Vehicle{
                   trip_update: build(:trip_update),
                   position: build(:vehicle_position),
                   ocs_trips: %{
                     current: build(:ocs_trip),
                     next: [],
                     past: []
                   }
                 }
               ])
    end

    test "missing_current_actual_departure_time (not logged if trip has nonrev origin)" do
      assert %{
               missing_current_actual_departure_time: []
             } =
               TripMatcher.statistics([
                 %Vehicle{
                   trip_update: build(:trip_update),
                   position: build(:vehicle_position),
                   ocs_trips: %{
                     current: build(:ocs_trip, origin_station: "CABOT YARD", departed: true),
                     next: [],
                     past: []
                   }
                 }
               ])
    end

    test "missing_current_arrival_station" do
      assert %{
               missing_current_arrival_station: []
             } =
               TripMatcher.statistics([
                 %Vehicle{
                   trip_update: build(:trip_update),
                   position: build(:vehicle_position),
                   ocs_trips: %{
                     current:
                       build(
                         :ocs_trip,
                         destination_station: "place-alfcl"
                       ),
                     next: [],
                     past: []
                   }
                 }
               ])
    end

    test "missing_current_scheduled_arrival_time" do
      assert %{
               missing_current_scheduled_arrival_time: []
             } =
               TripMatcher.statistics([
                 %Vehicle{
                   trip_update: build(:trip_update),
                   position: build(:vehicle_position),
                   ocs_trips: %{
                     current:
                       build(
                         :ocs_trip,
                         scheduled_arrival: ~U[2025-06-06 13:00:00Z]
                       ),
                     next: [],
                     past: []
                   }
                 }
               ])
    end

    test "missing_current_estimated_arrival_time" do
      assert %{
               missing_current_estimated_arrival_time: []
             } =
               TripMatcher.statistics([
                 %Vehicle{
                   trip_update: build(:trip_update),
                   position: build(:vehicle_position),
                   ocs_trips: %{
                     current: nil,
                     next: [],
                     past: []
                   }
                 }
               ])
    end

    test "missing_next_departure_station" do
      assert %{
               missing_next_departure_station: []
             } =
               TripMatcher.statistics([
                 %Vehicle{
                   trip_update: nil,
                   position: build(:vehicle_position),
                   ocs_trips: %{
                     current: nil,
                     next: [build(:ocs_trip, origin_station: "place-alfcl")],
                     past: []
                   }
                 }
               ])
    end

    test "missing_next_scheduled_departure_time" do
      assert %{
               missing_next_scheduled_departure_time: []
             } =
               TripMatcher.statistics([
                 %Vehicle{
                   trip_update: nil,
                   position: build(:vehicle_position),
                   ocs_trips: %{
                     current: nil,
                     next: [build(:ocs_trip, scheduled_departure: ~U[2025-06-06 12:00:00Z])],
                     past: []
                   }
                 }
               ])
    end

    test "missing_next_arrival_station" do
      assert %{
               missing_next_arrival_station: []
             } =
               TripMatcher.statistics([
                 %Vehicle{
                   trip_update: nil,
                   position: build(:vehicle_position),
                   ocs_trips: %{
                     current: nil,
                     next: [build(:ocs_trip, destination_station: "place-asmnl")],
                     past: []
                   }
                 }
               ])
    end

    test "missing_next_scheduled_arrival_time" do
      assert %{
               missing_next_scheduled_arrival_time: []
             } =
               TripMatcher.statistics([
                 %Vehicle{
                   trip_update: nil,
                   position: build(:vehicle_position),
                   ocs_trips: %{
                     current: nil,
                     next: [build(:ocs_trip, scheduled_arrival: ~U[2025-06-06 13:00:00Z])],
                     past: []
                   }
                 }
               ])
    end

    test "large_delta_between_scheduled_actual_departures reports mid-trip vehicles with departure delta at least 45 minutes" do
      assert %{
               large_delta_between_scheduled_actual_departures: [
                 "OL_VEHICLE_OVER_45",
                 "RL_VEHICLE_OVER_45"
               ]
             } =
               TripMatcher.statistics([
                 # just departed Alewife -- filtered out
                 build(:vehicle,
                   ocs_trips: %{
                     current:
                       build(:ocs_trip,
                         departed: true,
                         actual_departure: ~U[2026-08-21 12:46:00Z],
                         scheduled_departure: ~U[2026-08-21 12:00:00Z]
                       ),
                     next: [],
                     past: []
                   },
                   position:
                     build(:vehicle_position,
                       vehicle_id: "VEHICLE_APPROACHING_DAVIS",
                       station_id: "place-davis"
                     )
                 ),
                 # just departed Oak Grove -- filtered out
                 build(:vehicle,
                   ocs_trips: %{
                     current:
                       build(:ocs_trip,
                         rail_line: :orange,
                         departed: true,
                         actual_departure: ~U[2026-08-21 12:46:00Z],
                         scheduled_departure: ~U[2026-08-21 12:00:00Z]
                       ),
                     next: [],
                     past: []
                   },
                   position:
                     build(:vehicle_position,
                       route_id: :Orange,
                       vehicle_id: "VEHICLE_APPROACHING_MALDEN",
                       station_id: "place-mlmnl"
                     )
                 ),
                 # just departed Ashmont -- filtered out
                 build(:vehicle,
                   ocs_trips: %{
                     current:
                       build(:ocs_trip,
                         departed: true,
                         actual_departure: ~U[2026-08-21 12:46:00Z],
                         scheduled_departure: ~U[2026-08-21 12:00:00Z]
                       ),
                     next: [],
                     past: []
                   },
                   position:
                     build(:vehicle_position,
                       vehicle_id: "VEHICLE_APPROACHING_SHAWMUT",
                       station_id: "place-smmnl",
                       current_status: :IN_TRANSIT_TO,
                       direction: 1
                     )
                 ),
                 # just departed Braintree -- filtered out
                 build(:vehicle,
                   ocs_trips: %{
                     current:
                       build(:ocs_trip,
                         departed: true,
                         actual_departure: ~U[2026-08-21 12:46:00Z],
                         scheduled_departure: ~U[2026-08-21 12:00:00Z]
                       ),
                     next: [],
                     past: []
                   },
                   position:
                     build(:vehicle_position,
                       vehicle_id: "VEHICLE_APPROACHING_QUINCY_ADAMS",
                       station_id: "place-qamnl",
                       current_status: :IN_TRANSIT_TO,
                       direction: 1
                     )
                 ),
                 # near Braintree -- filtered out
                 build(:vehicle,
                   ocs_trips: %{
                     current:
                       build(:ocs_trip,
                         departed: true,
                         actual_departure: ~U[2026-08-21 12:46:00Z],
                         scheduled_departure: ~U[2026-08-21 12:00:00Z]
                       ),
                     next: [],
                     past: []
                   },
                   position:
                     build(:vehicle_position,
                       vehicle_id: "VEHICLE_APPROACHING_BRAINTREE",
                       station_id: "place-brntn"
                     )
                 ),
                 # no station_id -- filtered out
                 build(:vehicle,
                   ocs_trips: %{
                     current:
                       build(:ocs_trip,
                         departed: true,
                         actual_departure: ~U[2026-08-21 12:46:00Z],
                         scheduled_departure: ~U[2026-08-21 12:00:00Z]
                       ),
                     next: [],
                     past: []
                   },
                   position:
                     build(:vehicle_position,
                       vehicle_id: "VEHICLE_OVER_45_NO_STATION",
                       station_id: nil
                     )
                 ),
                 # Red Line: over 45 minutes since scheduled departure -- included
                 build(:vehicle,
                   ocs_trips: %{
                     current:
                       build(:ocs_trip,
                         departed: true,
                         actual_departure: ~U[2026-08-21 12:46:00Z],
                         scheduled_departure: ~U[2026-08-21 12:00:00Z]
                       ),
                     next: [],
                     past: []
                   },
                   position:
                     build(:vehicle_position,
                       vehicle_id: "RL_VEHICLE_OVER_45",
                       station_id: "place-jfk"
                     )
                 ),
                 # Orange Line: over 45 minutes since scheduled departure -- included
                 build(:vehicle,
                   ocs_trips: %{
                     current:
                       build(:ocs_trip,
                         rail_line: :orange,
                         departed: true,
                         actual_departure: ~U[2026-08-21 12:46:00Z],
                         scheduled_departure: ~U[2026-08-21 12:00:00Z]
                       ),
                     next: [],
                     past: []
                   },
                   position:
                     build(:vehicle_position,
                       route_id: :Orange,
                       vehicle_id: "OL_VEHICLE_OVER_45",
                       station_id: "place-jfk"
                     )
                 ),
                 # vehicle that departed < 45 minutes since scheduled departure -- filtered out
                 build(:vehicle,
                   ocs_trips: %{
                     current:
                       build(:ocs_trip,
                         departed: true,
                         actual_departure: ~U[2026-08-21 12:30:00Z],
                         scheduled_departure: ~U[2026-08-21 12:00:00Z]
                       ),
                     next: [],
                     past: []
                   },
                   position:
                     build(:vehicle_position,
                       vehicle_id: "VEHICLE_UNDER_45"
                     )
                 )
               ])
    end

    test "total counts all vehicles" do
      assert %{
               total: 3
             } =
               TripMatcher.statistics([
                 build(:vehicle),
                 build(:vehicle),
                 build(:vehicle)
               ])
    end
  end

  describe "populate_actual_departures" do
    test "gets an actual departure from the events based on vehicle_id" do
      ocs_trip = build(:ocs_trip, train_uid: "5484208E")

      vehicle =
        build(:vehicle,
          position: build(:vehicle_position, direction: 1),
          ocs_trips: %{current: ocs_trip, past: []}
        )

      events = %{
        {"5484208E", "place-asmnl"} => build(:vehicle_event, timestamp: ~U[2025-07-08 16:05:24Z])
      }

      assert [%{ocs_trips: %{current: %{actual_departure: ~U[2025-07-08 16:05:24Z]}}}] =
               TripMatcher.populate_actual_departures([vehicle], events)
    end

    test "uses the updated origin if specified" do
      ocs_trip =
        build(:ocs_trip,
          train_uid: "5484208E",
          origin_station: "SHAWMUT",
          origin_station_updated: "ASHMONT"
        )

      vehicle =
        build(:vehicle,
          position: build(:vehicle_position, direction: 1),
          ocs_trips: %{current: ocs_trip, past: []}
        )

      events = %{
        {"5484208E", "place-asmnl"} => build(:vehicle_event, timestamp: ~U[2025-07-08 16:05:24Z])
      }

      assert [%{ocs_trips: %{current: %{actual_departure: ~U[2025-07-08 16:05:24Z]}}}] =
               TripMatcher.populate_actual_departures([vehicle], events)
    end

    test "can handle multiple" do
      ocs_trip = build(:ocs_trip, uid: "trip1", train_uid: "5484208E")
      ocs_trip2 = build(:ocs_trip, uid: "trip2", train_uid: "5484208F")
      ocs_trip3 = build(:ocs_trip, uid: "trip3", train_uid: "5484208G")

      vehicle =
        build(:vehicle,
          position: build(:vehicle_position, direction: 1),
          ocs_trips: %{current: ocs_trip, past: []}
        )

      vehicle2 =
        build(:vehicle,
          position: build(:vehicle_position, direction: 1),
          ocs_trips: %{current: ocs_trip2, past: []}
        )

      vehicle3 =
        build(:vehicle,
          position: build(:vehicle_position, direction: 1),
          ocs_trips: %{current: ocs_trip3, past: []}
        )

      events = %{
        {"5484208E", "place-asmnl"} => build(:vehicle_event, timestamp: ~U[2025-07-08 16:05:24Z]),
        {"5484208F", "place-asmnl"} => build(:vehicle_event, timestamp: ~U[2025-07-08 16:25:24Z])
      }

      assert [
               %{
                 ocs_trips: %{
                   current: %{
                     departed: true,
                     actual_departure: ~U[2025-07-08 16:05:24Z]
                   }
                 }
               },
               %{
                 ocs_trips: %{
                   current: %{
                     departed: true,
                     actual_departure: ~U[2025-07-08 16:25:24Z]
                   }
                 }
               },
               %{
                 ocs_trips: %{
                   current: %{
                     departed: true,
                     actual_departure: nil
                   }
                 }
               }
             ] =
               TripMatcher.populate_actual_departures([vehicle, vehicle2, vehicle3], events)
    end

    test "departures from other stations do not apply" do
      ocs_trip = build(:ocs_trip, train_uid: "5484208E")

      vehicle =
        build(:vehicle,
          position: build(:vehicle_position, direction: 1),
          ocs_trips: %{current: ocs_trip, past: []}
        )

      # The OCS trip starts at Ashmont
      events = %{
        {"5484208E", "place-harsq"} => build(:vehicle_event, timestamp: ~U[2025-07-08 16:05:24Z])
      }

      assert [%{ocs_trips: %{current: %{departed: true, actual_departure: nil}}}] =
               TripMatcher.populate_actual_departures([vehicle], events)
    end

    test "does not mark an early OCS trip assignment as departed until vehicle has turned" do
      # Scenario:
      # - Vehicle is northbound, approaching Alewife.
      # - OCS issues an early ASN message to the next southbound trip.
      ocs_trip =
        build(:ocs_trip,
          origin_station: "ALEWIFE",
          destination_station: "ASHMONT"
        )

      # Vehicle should not be marked departed because it hasn't actually reached Alewife yet
      # and turned around
      vehicle =
        build(:vehicle,
          position:
            build(:vehicle_position,
              station_id: "place-alfcl",
              current_status: :INCOMING_AT,
              direction: 1
            ),
          ocs_trips: %{current: ocs_trip, past: []}
        )

      assert [%{ocs_trips: %{current: %{departed: nil, actual_departure: nil}}}] =
               TripMatcher.populate_actual_departures([vehicle], %{})

      # Later, vehicle actually departs and is now approaching Davis southbound. Should
      # now be marked departed.
      vehicle =
        build(:vehicle,
          position:
            build(:vehicle_position,
              station_id: "place-davis",
              current_status: :INCOMING_AT,
              direction: 0
            ),
          ocs_trips: %{current: ocs_trip, past: []}
        )

      assert [%{ocs_trips: %{current: %{departed: true, actual_departure: nil}}}] =
               TripMatcher.populate_actual_departures([vehicle], %{})
    end

    test "does not falsely match a departure from an earlier trip" do
      # Scenario: Vehicle making multiple trips:
      #   trip_1: Park St to Braintree
      #   trip_2: Braintree to Park St
      #   trip_3: Part St to Braintree
      # Current trip is trip_3, but the departure from Park St was not detected
      # so there is no VehicleEvent. However there is a VehicleEvent for the prior
      # departure on trip_1

      trip_1 =
        insert(:ocs_trip,
          uid: "11111111",
          train_uid: "5484208E",
          scheduled_departure: ~U[2025-07-08 18:00:00Z],
          origin_station: "PARK STREET [R]",
          destination_station: "BRAINTREE"
        )

      trip_2 =
        insert(:ocs_trip,
          uid: "22222222",
          train_uid: "5484208E",
          scheduled_departure: ~U[2025-07-08 18:45:00Z],
          origin_station: "BRAINTREE",
          destination_station: "PARK STREET [R]"
        )

      trip_3 =
        insert(:ocs_trip,
          uid: "33333333",
          train_uid: "5484208E",
          scheduled_departure: ~U[2025-07-08 19:30:00Z],
          origin_station: "PARK STREET [R]",
          destination_station: "BRAINTREE"
        )

      vehicle = build(:vehicle, ocs_trips: %{current: trip_3, past: [trip_2, trip_1]})

      # Departure event for trip_1, not current trip. Still within cutoff time
      events = %{
        {"5484208E", "place-pktrm"} =>
          build(:vehicle_event,
            station_id: "place-pktrm",
            vehicle_id: "5484208E",
            direction_id: 0,
            timestamp: ~U[2025-07-08 18:05:00Z]
          )
      }

      assert [%{ocs_trips: %{current: %{departed: true, actual_departure: nil}}}] =
               TripMatcher.populate_actual_departures([vehicle], events)
    end

    test "does not get actual departure when haven't left yet (must be an older event)" do
      ocs_trip = build(:ocs_trip, train_uid: "5484208E")

      vehicle =
        build(:vehicle,
          ocs_trips: %{current: ocs_trip, past: []},
          position:
            build(
              :vehicle_position,
              station_id: "place-asmnl",
              current_status: :STOPPED_AT
            )
        )

      events = %{
        {"5484208E", "place-asmnl"} => build(:vehicle_event, timestamp: ~U[2025-07-08 16:05:24Z])
      }

      assert [%{ocs_trips: %{current: %{departed: nil, actual_departure: nil}}}] =
               TripMatcher.populate_actual_departures([vehicle], events)
    end

    test "does not get actual departure when south of Ashmont/east of Wonderland in the turnaround" do
      ashmont_ocs_trip = build(:ocs_trip, train_uid: "5484208E")

      wonderland_ocs_trip =
        build(:ocs_trip,
          rail_line: :blue,
          origin_station: "WONDERLAND",
          destination_station: "BOWDOIN",
          train_uid: "548D54C8"
        )

      ashmont_vehicle =
        build(:vehicle,
          ocs_trips: %{current: ashmont_ocs_trip, past: []},
          position:
            build(
              :vehicle_position,
              station_id: "place-asmnl",
              current_status: :IN_TRANSIT_TO,
              direction: 1
            )
        )

      wonderland_vehicle =
        build(:vehicle,
          ocs_trips: %{current: wonderland_ocs_trip, past: []},
          position:
            build(:vehicle_position,
              vehicle_id: "B-548D54C8",
              route_id: :Blue,
              station_id: "place-wondl",
              direction: 0,
              current_status: :IN_TRANSIT_TO
            )
        )

      events = %{
        {"5484208E", "place-asmnl"} => build(:vehicle_event, timestamp: ~U[2025-07-08 16:05:24Z]),
        {"548D54C8", "place-wondl"} =>
          build(:vehicle_event,
            rail_line: :blue,
            vehicle_id: wonderland_ocs_trip.train_uid,
            station_id: "place-wondl",
            direction_id: 0,
            timestamp: ~U[2025-07-08 15:55:00Z]
          )
      }

      assert [
               %{ocs_trips: %{current: %{departed: nil, actual_departure: nil}}},
               %{ocs_trips: %{current: %{departed: nil, actual_departure: nil}}}
             ] =
               TripMatcher.populate_actual_departures(
                 [ashmont_vehicle, wonderland_vehicle],
                 events
               )
    end
  end
end
