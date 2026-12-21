defmodule Realtime.Data.StationsTest do
  use ExUnit.Case, async: true

  alias Realtime.Data.Stations

  describe "direction_from_stations" do
    test "red line: handles alewife <--> ashmont branches" do
      # Endpoint to endpoint
      assert 0 == Stations.direction_from_stations(:red, "place-alfcl", "place-asmnl")
      assert 1 == Stations.direction_from_stations(:red, "place-asmnl", "place-alfcl")
      # Midline to midline
      assert 0 == Stations.direction_from_stations(:red, "place-pktrm", "place-smmnl")
      assert 1 == Stations.direction_from_stations(:red, "place-smmnl", "place-pktrm")
      # JFK
      assert 0 == Stations.direction_from_stations(:red, "place-alfcl", "place-jfk")
      assert 1 == Stations.direction_from_stations(:red, "place-jfk", "place-alfcl")
      assert 1 == Stations.direction_from_stations(:red, "place-asmnl", "place-jfk")
      assert 0 == Stations.direction_from_stations(:red, "place-jfk", "place-asmnl")
    end

    test "red line: handles alewife <--> braintree branches" do
      # Endpoint to endpoint
      assert 0 == Stations.direction_from_stations(:red, "place-alfcl", "place-brntn")
      assert 1 == Stations.direction_from_stations(:red, "place-brntn", "place-alfcl")
      # Midline to midline
      assert 0 == Stations.direction_from_stations(:red, "place-pktrm", "place-qnctr")
      assert 1 == Stations.direction_from_stations(:red, "place-qnctr", "place-pktrm")
      # JFK
      assert 0 == Stations.direction_from_stations(:red, "place-alfcl", "place-jfk")
      assert 1 == Stations.direction_from_stations(:red, "place-jfk", "place-alfcl")
      assert 1 == Stations.direction_from_stations(:red, "place-brntn", "place-jfk")
      assert 0 == Stations.direction_from_stations(:red, "place-jfk", "place-brntn")
    end

    test "red line: handles ashmont <--> braintree branches" do
      # To go from one southern branch to the other, it is assumed that the train must
      # travel north, at least to JFK. Therefore the answer should always be "northbound"
      assert 1 == Stations.direction_from_stations(:red, "place-asmnl", "place-brntn")
      assert 1 == Stations.direction_from_stations(:red, "place-brntn", "place-asmnl")
      assert 1 == Stations.direction_from_stations(:red, "place-smmnl", "place-qnctr")
      assert 1 == Stations.direction_from_stations(:red, "place-qnctr", "place-smmnl")
    end

    test "red line: handles endpoints within same branch" do
      # Alewife <--> Downtown Crossing
      assert 0 == Stations.direction_from_stations(:red, "place-alfcl", "place-dwnxg")
      assert 1 == Stations.direction_from_stations(:red, "place-dwnxg", "place-alfcl")
      # Shawmut <--> Ashmont
      assert 0 == Stations.direction_from_stations(:red, "place-smmnl", "place-asmnl")
      assert 1 == Stations.direction_from_stations(:red, "place-asmnl", "place-smmnl")
      # Quincy Center <--> Braintree
      assert 0 == Stations.direction_from_stations(:red, "place-qnctr", "place-brntn")
      assert 1 == Stations.direction_from_stations(:red, "place-brntn", "place-qnctr")
    end

    test "orange line: handles oak grove <--> forest hills" do
      # Endpoint to endpoint
      assert 0 == Stations.direction_from_stations(:orange, "place-ogmnl", "place-forhl")
      assert 1 == Stations.direction_from_stations(:orange, "place-forhl", "place-ogmnl")
      # Midline to midline
      assert 0 == Stations.direction_from_stations(:orange, "place-north", "place-rugg")
      assert 1 == Stations.direction_from_stations(:orange, "place-rugg", "place-north")
      # Stations shared with other lines
      assert 0 == Stations.direction_from_stations(:orange, "place-dwnxg", "place-forhl")
      assert 1 == Stations.direction_from_stations(:orange, "place-dwnxg", "place-ogmnl")
      assert 0 == Stations.direction_from_stations(:orange, "place-state", "place-forhl")
      assert 1 == Stations.direction_from_stations(:orange, "place-state", "place-ogmnl")
    end

    test "blue line: handles wonderland <--> bowdoin" do
      # Endpoint to endpoint
      assert 0 == Stations.direction_from_stations(:blue, "place-wondl", "place-bomnl")
      assert 1 == Stations.direction_from_stations(:blue, "place-bomnl", "place-wondl")
      # Midline to midline
      assert 0 == Stations.direction_from_stations(:blue, "place-aport", "place-aqucl")
      assert 1 == Stations.direction_from_stations(:blue, "place-aqucl", "place-aport")
      # Station shared with another line
      assert 0 == Stations.direction_from_stations(:blue, "place-state", "place-bomnl")
      assert 1 == Stations.direction_from_stations(:blue, "place-state", "place-wondl")
    end

    test "returns ambiguous for stations not on the given rail line" do
      assert :ambiguous == Stations.direction_from_stations(:orange, "place-ogmnl", "place-alfcl")
      assert :ambiguous == Stations.direction_from_stations(:blue, "place-wondl", "place-forhl")
      assert :ambiguous == Stations.direction_from_stations(:red, "place-ogmnl", "place-forhl")
      assert :ambiguous == Stations.direction_from_stations(:none, "place-alfcl", "place-asmnl")
    end

    test "returns ambiguous for missing endpoints" do
      assert :ambiguous == Stations.direction_from_stations(:red, "place-alfcl", nil)
      assert :ambiguous == Stations.direction_from_stations(:red, nil, "place-asmnl")
      assert :ambiguous == Stations.direction_from_stations(:red, nil, nil)
    end

    test "returns ambiguous for same station" do
      assert :ambiguous == Stations.direction_from_stations(:red, "place-pktrm", "place-pktrm")
    end

    test "returns ambiguous for unknown stations" do
      assert :ambiguous == Stations.direction_from_stations(:red, "place-alfcl", "test")
      assert :ambiguous == Stations.direction_from_stations(:red, "test", "place-asmnl")
      assert :ambiguous == Stations.direction_from_stations(:red, "test", "test")
      assert :ambiguous == Stations.direction_from_stations(:red, "dollywood", "test")
    end
  end

  describe "next_stations" do
    test "uses the given line for stations shared between lines" do
      assert ["place-sstat"] == Stations.next_stations(:red, "place-dwnxg", 0)
      assert ["place-chncl"] == Stations.next_stations(:orange, "place-dwnxg", 0)
      assert ["place-dwnxg"] == Stations.next_stations(:orange, "place-state", 0)
      assert ["place-gover"] == Stations.next_stations(:blue, "place-state", 0)
    end
  end
end
