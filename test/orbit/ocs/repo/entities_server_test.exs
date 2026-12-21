defmodule Orbit.Ocs.EntitiesServerTest do
  use Orbit.DataCase
  use Mimic

  alias Orbit.Ocs.EntitiesServer
  alias Orbit.Ocs.Trip
  alias Orbit.Repo

  import Orbit.Factory

  @mock_start_time DateTime.from_iso8601("2025-07-07T12:00:00.000-04:00") |> elem(1)
  @mock_start_time_plus_3 DateTime.from_iso8601("2025-07-07T12:00:03.000-04:00") |> elem(1)
  @mock_start_time_plus_5 DateTime.from_iso8601("2025-07-07T12:00:05.000-04:00") |> elem(1)

  setup :set_mimic_global

  setup do
    stub(DateTime, :utc_now, fn -> @mock_start_time end)

    # Seed initial trips
    build(:trip)
    |> Trip.changeset()
    |> Repo.insert!()

    {:ok, _} = start_supervised({EntitiesServer, [schedule_pushes?: false]})
    :ok
  end

  test "subscribed client gets server PID on subscribing" do
    assert is_pid(EntitiesServer.subscribe(self()))
  end

  test "changes are not pushed until throttle time" do
    EntitiesServer.subscribe(self())

    stub(DateTime, :utc_now, fn -> @mock_start_time_plus_3 end)
    message = build(:tsch_new, trip_uid: "22222")
    EntitiesServer.new_messages([message])

    refute_receive {:new_data, :ocs_trips, _}

    stub(DateTime, :utc_now, fn -> @mock_start_time_plus_5 end)
    message = build(:tsch_new, trip_uid: "33333")
    EntitiesServer.new_messages([message])

    assert_receive {:new_data, :ocs_trips, %{entities: trips, timestamp: _}}

    assert Enum.any?(trips, fn trip -> trip.uid == "11111" end)
    assert Enum.any?(trips, fn trip -> trip.uid == "22222" end)
    assert Enum.any?(trips, fn trip -> trip.uid == "33333" end)
  end

  test "ensure_push triggers a send if too much time has passed" do
    pid = EntitiesServer.subscribe(self())

    message = build(:tsch_new, trip_uid: "22222")
    EntitiesServer.new_messages(pid, [message])

    refute_receive {:new_data, :ocs_trips, _}

    stub(DateTime, :utc_now, fn -> @mock_start_time_plus_3 end)
    send(pid, :ensure_push)
    refute_receive {:new_data, :ocs_trips, _}

    stub(DateTime, :utc_now, fn -> @mock_start_time_plus_5 end)
    send(pid, :ensure_push)
    assert_receive {:new_data, :ocs_trips, %{entities: trips, timestamp: _}}
    assert Enum.any?(trips, fn trip -> trip.uid == "11111" end)
    assert Enum.any?(trips, fn trip -> trip.uid == "22222" end)
  end
end
