defmodule Realtime.Data.Stations do
  alias Orbit.RailLine

  @spec platforms_to_stations :: %{required(String.t()) => String.t()}
  def platforms_to_stations do
    %{
      # generally the pattern is southbound platform followed by northbound platform for stations listed twice
      # there are exceptions like Alewife which has a general stop_id and also child ids for the different tracks
      "Alewife-01" => "place-alfcl",
      "Alewife-02" => "place-alfcl",
      "70061" => "place-alfcl",
      "70063" => "place-davis",
      "70064" => "place-davis",
      "70065" => "place-portr",
      "70066" => "place-portr",
      "70067" => "place-harsq",
      "70068" => "place-harsq",
      "70069" => "place-cntsq",
      "70070" => "place-cntsq",
      "70071" => "place-knncl",
      "70072" => "place-knncl",
      "70073" => "place-chmnl",
      "70074" => "place-chmnl",
      "70075" => "place-pktrm",
      "70076" => "place-pktrm",
      "70077" => "place-dwnxg",
      "70078" => "place-dwnxg",
      "70079" => "place-sstat",
      "70080" => "place-sstat",
      "70081" => "place-brdwy",
      "70082" => "place-brdwy",
      "70083" => "place-andrw",
      "70084" => "place-andrw",
      # Red line Ashmont branch
      "70085" => "place-jfk",
      "70086" => "place-jfk",
      "70087" => "place-shmnl",
      "70088" => "place-shmnl",
      "70089" => "place-fldcr",
      "70090" => "place-fldcr",
      "70091" => "place-smmnl",
      "70092" => "place-smmnl",
      "70093" => "place-asmnl",
      "70094" => "place-asmnl",
      # Red line Braintree branch
      "70095" => "place-jfk",
      "70096" => "place-jfk",
      "70097" => "place-nqncy",
      "70098" => "place-nqncy",
      "70099" => "place-wlsta",
      "70100" => "place-wlsta",
      "70101" => "place-qnctr",
      "70102" => "place-qnctr",
      "70103" => "place-qamnl",
      "70104" => "place-qamnl",
      "70105" => "place-brntn",
      "Braintree-01" => "place-brntn",
      "Braintree-02" => "place-brntn",
      # Orange line
      "70001" => "place-forhl",
      "Forest Hills-01" => "place-forhl",
      "Forest Hills-02" => "place-forhl",
      "70002" => "place-grnst",
      "70003" => "place-grnst",
      "70004" => "place-sbmnl",
      "70005" => "place-sbmnl",
      "70006" => "place-jaksn",
      "70007" => "place-jaksn",
      "70008" => "place-rcmnl",
      "70009" => "place-rcmnl",
      "70010" => "place-rugg",
      "70011" => "place-rugg",
      "70012" => "place-masta",
      "70013" => "place-masta",
      "70014" => "place-bbsta",
      "70015" => "place-bbsta",
      "70016" => "place-tumnl",
      "70017" => "place-tumnl",
      "70018" => "place-chncl",
      "70019" => "place-chncl",
      "70020" => "place-dwnxg",
      "70021" => "place-dwnxg",
      "70022" => "place-state",
      "70023" => "place-state",
      "70024" => "place-haecl",
      "70025" => "place-haecl",
      "70026" => "place-north",
      "70027" => "place-north",
      "70028" => "place-ccmnl",
      "70029" => "place-ccmnl",
      "70030" => "place-sull",
      "70031" => "place-sull",
      "70278" => "place-astao",
      "70279" => "place-astao",
      "70032" => "place-welln",
      "70033" => "place-welln",
      "70034" => "place-mlmnl",
      "70035" => "place-mlmnl",
      "70036" => "place-ogmnl",
      "Oak Grove-01" => "place-ogmnl",
      "Oak Grove-02" => "place-ogmnl",
      # Blue line
      "70038" => "place-bomnl",
      "70838" => "place-bomnl",
      "70039" => "place-gover",
      "70040" => "place-gover",
      "70041" => "place-state",
      "70042" => "place-state",
      "70043" => "place-aqucl",
      "70044" => "place-aqucl",
      "70045" => "place-mvbcl",
      "70046" => "place-mvbcl",
      "70047" => "place-aport",
      "70048" => "place-aport",
      "70049" => "place-wimnl",
      "70050" => "place-wimnl",
      "70051" => "place-orhte",
      "70052" => "place-orhte",
      "70053" => "place-sdmnl",
      "70054" => "place-sdmnl",
      "70055" => "place-bmmnl",
      "70056" => "place-bmmnl",
      "70057" => "place-rbmnl",
      "70058" => "place-rbmnl",
      "70059" => "place-wondl",
      "70060" => "place-wondl"
    }
  end

  @spec next_stations(RailLine.t(), String.t() | nil, integer()) :: [String.t()]
  def next_stations(rail_line, station_id, direction) do
    case {rail_line, station_id, direction} do
      # Red Line Southbound
      {:red, "place-alfcl", 0} -> ["place-davis"]
      {:red, "place-davis", 0} -> ["place-portr"]
      {:red, "place-portr", 0} -> ["place-harsq"]
      {:red, "place-harsq", 0} -> ["place-cntsq"]
      {:red, "place-cntsq", 0} -> ["place-knncl"]
      {:red, "place-knncl", 0} -> ["place-chmnl"]
      {:red, "place-chmnl", 0} -> ["place-pktrm"]
      {:red, "place-pktrm", 0} -> ["place-dwnxg"]
      {:red, "place-dwnxg", 0} -> ["place-sstat"]
      {:red, "place-sstat", 0} -> ["place-brdwy"]
      {:red, "place-brdwy", 0} -> ["place-andrw"]
      {:red, "place-andrw", 0} -> ["place-jfk"]
      {:red, "place-jfk", 0} -> ["place-shmnl", "place-nqncy"]
      {:red, "place-shmnl", 0} -> ["place-fldcr"]
      {:red, "place-fldcr", 0} -> ["place-smmnl"]
      {:red, "place-smmnl", 0} -> ["place-asmnl"]
      {:red, "place-asmnl", 0} -> []
      {:red, "place-nqncy", 0} -> ["place-wlsta"]
      {:red, "place-wlsta", 0} -> ["place-qnctr"]
      {:red, "place-qnctr", 0} -> ["place-qamnl"]
      {:red, "place-qamnl", 0} -> ["place-brntn"]
      {:red, "place-brntn", 0} -> []
      # Red Line Northbound
      {:red, "place-alfcl", 1} -> []
      {:red, "place-davis", 1} -> ["place-alfcl"]
      {:red, "place-portr", 1} -> ["place-davis"]
      {:red, "place-harsq", 1} -> ["place-portr"]
      {:red, "place-cntsq", 1} -> ["place-harsq"]
      {:red, "place-knncl", 1} -> ["place-cntsq"]
      {:red, "place-chmnl", 1} -> ["place-knncl"]
      {:red, "place-pktrm", 1} -> ["place-chmnl"]
      {:red, "place-dwnxg", 1} -> ["place-pktrm"]
      {:red, "place-sstat", 1} -> ["place-dwnxg"]
      {:red, "place-brdwy", 1} -> ["place-sstat"]
      {:red, "place-andrw", 1} -> ["place-brdwy"]
      {:red, "place-jfk", 1} -> ["place-andrw"]
      {:red, "place-shmnl", 1} -> ["place-jfk"]
      {:red, "place-fldcr", 1} -> ["place-shmnl"]
      {:red, "place-smmnl", 1} -> ["place-fldcr"]
      {:red, "place-asmnl", 1} -> ["place-smmnl"]
      {:red, "place-nqncy", 1} -> ["place-jfk"]
      {:red, "place-wlsta", 1} -> ["place-nqncy"]
      {:red, "place-qnctr", 1} -> ["place-wlsta"]
      {:red, "place-qamnl", 1} -> ["place-qnctr"]
      {:red, "place-brntn", 1} -> ["place-qamnl"]
      # Orange Line Southbound
      {:orange, "place-ogmnl", 0} -> ["place-mlmnl"]
      {:orange, "place-mlmnl", 0} -> ["place-welln"]
      {:orange, "place-welln", 0} -> ["place-astao"]
      {:orange, "place-astao", 0} -> ["place-sull"]
      {:orange, "place-sull", 0} -> ["place-ccmnl"]
      {:orange, "place-ccmnl", 0} -> ["place-north"]
      {:orange, "place-north", 0} -> ["place-haecl"]
      {:orange, "place-haecl", 0} -> ["place-state"]
      {:orange, "place-state", 0} -> ["place-dwnxg"]
      {:orange, "place-dwnxg", 0} -> ["place-chncl"]
      {:orange, "place-chncl", 0} -> ["place-tumnl"]
      {:orange, "place-tumnl", 0} -> ["place-bbsta"]
      {:orange, "place-bbsta", 0} -> ["place-masta"]
      {:orange, "place-masta", 0} -> ["place-rugg"]
      {:orange, "place-rugg", 0} -> ["place-rcmnl"]
      {:orange, "place-rcmnl", 0} -> ["place-jaksn"]
      {:orange, "place-jaksn", 0} -> ["place-sbmnl"]
      {:orange, "place-sbmnl", 0} -> ["place-grnst"]
      {:orange, "place-grnst", 0} -> ["place-forhl"]
      {:orange, "place-forhl", 0} -> []
      # Orange Line Northbound
      {:orange, "place-ogmnl", 1} -> []
      {:orange, "place-mlmnl", 1} -> ["place-ogmnl"]
      {:orange, "place-welln", 1} -> ["place-mlmnl"]
      {:orange, "place-astao", 1} -> ["place-welln"]
      {:orange, "place-sull", 1} -> ["place-astao"]
      {:orange, "place-ccmnl", 1} -> ["place-sull"]
      {:orange, "place-north", 1} -> ["place-ccmnl"]
      {:orange, "place-haecl", 1} -> ["place-north"]
      {:orange, "place-state", 1} -> ["place-haecl"]
      {:orange, "place-dwnxg", 1} -> ["place-state"]
      {:orange, "place-chncl", 1} -> ["place-dwnxg"]
      {:orange, "place-tumnl", 1} -> ["place-chncl"]
      {:orange, "place-bbsta", 1} -> ["place-tumnl"]
      {:orange, "place-masta", 1} -> ["place-bbsta"]
      {:orange, "place-rugg", 1} -> ["place-masta"]
      {:orange, "place-rcmnl", 1} -> ["place-rugg"]
      {:orange, "place-jaksn", 1} -> ["place-rcmnl"]
      {:orange, "place-sbmnl", 1} -> ["place-jaksn"]
      {:orange, "place-grnst", 1} -> ["place-sbmnl"]
      {:orange, "place-forhl", 1} -> ["place-grnst"]
      # Blue Line Southbound
      {:blue, "place-wondl", 0} -> ["place-rbmnl"]
      {:blue, "place-rbmnl", 0} -> ["place-bmmnl"]
      {:blue, "place-bmmnl", 0} -> ["place-sdmnl"]
      {:blue, "place-sdmnl", 0} -> ["place-orhte"]
      {:blue, "place-orhte", 0} -> ["place-wimnl"]
      {:blue, "place-wimnl", 0} -> ["place-aport"]
      {:blue, "place-aport", 0} -> ["place-mvbcl"]
      {:blue, "place-mvbcl", 0} -> ["place-aqucl"]
      {:blue, "place-aqucl", 0} -> ["place-state"]
      {:blue, "place-state", 0} -> ["place-gover"]
      {:blue, "place-gover", 0} -> ["place-bomnl"]
      {:blue, "place-bomnl", 0} -> []
      # Blue Line Northbound
      {:blue, "place-wondl", 1} -> []
      {:blue, "place-rbmnl", 1} -> ["place-wondl"]
      {:blue, "place-bmmnl", 1} -> ["place-rbmnl"]
      {:blue, "place-sdmnl", 1} -> ["place-bmmnl"]
      {:blue, "place-orhte", 1} -> ["place-sdmnl"]
      {:blue, "place-wimnl", 1} -> ["place-orhte"]
      {:blue, "place-aport", 1} -> ["place-wimnl"]
      {:blue, "place-mvbcl", 1} -> ["place-aport"]
      {:blue, "place-aqucl", 1} -> ["place-mvbcl"]
      {:blue, "place-state", 1} -> ["place-aqucl"]
      {:blue, "place-gover", 1} -> ["place-state"]
      {:blue, "place-bomnl", 1} -> ["place-gover"]
      _ -> []
    end
  end

  @spec direction_from_stations(RailLine.t(), String.t() | nil, String.t() | nil) ::
          :ambiguous | 0 | 1
  def direction_from_stations(rail_line, origin, dest) do
    case {station_segment_and_ordinal(rail_line, origin),
          station_segment_and_ordinal(rail_line, dest)} do
      {{:red_alewife, _}, {:red_braintree, _}} ->
        0

      {{:red_alewife, _}, {:red_ashmont, _}} ->
        0

      {{:red_braintree, _}, {:red_alewife, _}} ->
        1

      {{:red_ashmont, _}, {:red_alewife, _}} ->
        1

      # To go from Ashmont segment to Braintree segment, or vice versa, must first go north
      {{:red_ashmont, _}, {:red_braintree, _}} ->
        1

      {{:red_braintree, _}, {:red_ashmont, _}} ->
        1

      # Same segment, compare ordinals
      {{segment, ordinal_1}, {segment, ordinal_2}} when ordinal_1 != ordinal_2 ->
        if ordinal_1 < ordinal_2 do
          0
        else
          1
        end

      _ ->
        :ambiguous
    end
  end

  @type segment :: :red_alewife | :red_braintree | :red_ashmont | :orange | :blue
  @spec station_segment_and_ordinal(RailLine.t(), String.t() | nil) ::
          {segment(), non_neg_integer()} | nil
  defp station_segment_and_ordinal(rail_line, station_id) do
    case {rail_line, station_id} do
      # Red Line
      {:red, "place-alfcl"} -> {:red_alewife, 0}
      {:red, "place-davis"} -> {:red_alewife, 1}
      {:red, "place-portr"} -> {:red_alewife, 2}
      {:red, "place-harsq"} -> {:red_alewife, 3}
      {:red, "place-cntsq"} -> {:red_alewife, 4}
      {:red, "place-knncl"} -> {:red_alewife, 5}
      {:red, "place-chmnl"} -> {:red_alewife, 6}
      {:red, "place-pktrm"} -> {:red_alewife, 7}
      {:red, "place-dwnxg"} -> {:red_alewife, 8}
      {:red, "place-sstat"} -> {:red_alewife, 9}
      {:red, "place-brdwy"} -> {:red_alewife, 10}
      {:red, "place-andrw"} -> {:red_alewife, 11}
      {:red, "place-jfk"} -> {:red_alewife, 12}
      {:red, "place-shmnl"} -> {:red_ashmont, 0}
      {:red, "place-fldcr"} -> {:red_ashmont, 1}
      {:red, "place-smmnl"} -> {:red_ashmont, 2}
      {:red, "place-asmnl"} -> {:red_ashmont, 3}
      {:red, "place-nqncy"} -> {:red_braintree, 0}
      {:red, "place-wlsta"} -> {:red_braintree, 1}
      {:red, "place-qnctr"} -> {:red_braintree, 2}
      {:red, "place-qamnl"} -> {:red_braintree, 3}
      {:red, "place-brntn"} -> {:red_braintree, 4}
      # Orange Line
      {:orange, "place-ogmnl"} -> {:orange, 0}
      {:orange, "place-mlmnl"} -> {:orange, 1}
      {:orange, "place-welln"} -> {:orange, 2}
      {:orange, "place-astao"} -> {:orange, 3}
      {:orange, "place-sull"} -> {:orange, 4}
      {:orange, "place-ccmnl"} -> {:orange, 5}
      {:orange, "place-north"} -> {:orange, 6}
      {:orange, "place-haecl"} -> {:orange, 7}
      {:orange, "place-state"} -> {:orange, 8}
      {:orange, "place-dwnxg"} -> {:orange, 9}
      {:orange, "place-chncl"} -> {:orange, 10}
      {:orange, "place-tumnl"} -> {:orange, 11}
      {:orange, "place-bbsta"} -> {:orange, 12}
      {:orange, "place-masta"} -> {:orange, 13}
      {:orange, "place-rugg"} -> {:orange, 14}
      {:orange, "place-rcmnl"} -> {:orange, 15}
      {:orange, "place-jaksn"} -> {:orange, 16}
      {:orange, "place-sbmnl"} -> {:orange, 17}
      {:orange, "place-grnst"} -> {:orange, 18}
      {:orange, "place-forhl"} -> {:orange, 19}
      # Blue Line
      {:blue, "place-wondl"} -> {:blue, 0}
      {:blue, "place-rbmnl"} -> {:blue, 1}
      {:blue, "place-bmmnl"} -> {:blue, 2}
      {:blue, "place-sdmnl"} -> {:blue, 3}
      {:blue, "place-orhte"} -> {:blue, 4}
      {:blue, "place-wimnl"} -> {:blue, 5}
      {:blue, "place-aport"} -> {:blue, 6}
      {:blue, "place-mvbcl"} -> {:blue, 7}
      {:blue, "place-aqucl"} -> {:blue, 8}
      {:blue, "place-state"} -> {:blue, 9}
      {:blue, "place-gover"} -> {:blue, 10}
      {:blue, "place-bomnl"} -> {:blue, 11}
      _ -> nil
    end
  end
end
