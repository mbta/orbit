defmodule Realtime.Data.Stations do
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

  @spec next_stations(String.t() | nil, integer()) :: [String.t()]
  def next_stations(station_id, direction) do
    case {station_id, direction} do
      # Red Line Southbound
      {"place-alfcl", 0} -> ["place-davis"]
      {"place-davis", 0} -> ["place-portr"]
      {"place-portr", 0} -> ["place-harsq"]
      {"place-harsq", 0} -> ["place-cntsq"]
      {"place-cntsq", 0} -> ["place-knncl"]
      {"place-knncl", 0} -> ["place-chmnl"]
      {"place-chmnl", 0} -> ["place-pktrm"]
      {"place-pktrm", 0} -> ["place-dwnxg"]
      {"place-dwnxg", 0} -> ["place-sstat"]
      {"place-sstat", 0} -> ["place-brdwy"]
      {"place-brdwy", 0} -> ["place-andrw"]
      {"place-andrw", 0} -> ["place-jfk"]
      {"place-jfk", 0} -> ["place-shmnl", "place-nqncy"]
      {"place-shmnl", 0} -> ["place-fldcr"]
      {"place-fldcr", 0} -> ["place-smmnl"]
      {"place-smmnl", 0} -> ["place-asmnl"]
      {"place-asmnl", 0} -> []
      {"place-nqncy", 0} -> ["place-wlsta"]
      {"place-wlsta", 0} -> ["place-qnctr"]
      {"place-qnctr", 0} -> ["place-qamnl"]
      {"place-qamnl", 0} -> ["place-brntn"]
      {"place-brntn", 0} -> []
      # Red Line Northbound
      {"place-alfcl", 1} -> []
      {"place-davis", 1} -> ["place-alfcl"]
      {"place-portr", 1} -> ["place-davis"]
      {"place-harsq", 1} -> ["place-portr"]
      {"place-cntsq", 1} -> ["place-harsq"]
      {"place-knncl", 1} -> ["place-cntsq"]
      {"place-chmnl", 1} -> ["place-knncl"]
      {"place-pktrm", 1} -> ["place-chmnl"]
      {"place-dwnxg", 1} -> ["place-pktrm"]
      {"place-sstat", 1} -> ["place-dwnxg"]
      {"place-brdwy", 1} -> ["place-sstat"]
      {"place-andrw", 1} -> ["place-brdwy"]
      {"place-jfk", 1} -> ["place-andrw"]
      {"place-shmnl", 1} -> ["place-jfk"]
      {"place-fldcr", 1} -> ["place-shmnl"]
      {"place-smmnl", 1} -> ["place-fldcr"]
      {"place-asmnl", 1} -> ["place-smmnl"]
      {"place-nqncy", 1} -> ["place-jfk"]
      {"place-wlsta", 1} -> ["place-qnctr"]
      {"place-qnctr", 1} -> ["place-qamnl"]
      {"place-qamnl", 1} -> ["place-brntn"]
      {"place-brntn", 1} -> ["place-qamnl"]
      # Orange Line Southbound
      {"place-ogmnl", 0} -> ["place-mlmnl"]
      {"place-mlmnl", 0} -> ["place-welln"]
      {"place-welln", 0} -> ["place-astao"]
      {"place-astao", 0} -> ["place-sull"]
      {"place-sull", 0} -> ["place-ccmnl"]
      {"place-ccmnl", 0} -> ["place-north"]
      {"place-north", 0} -> ["place-haecl"]
      {"place-haecl", 0} -> ["place-state"]
      {"place-state", 0} -> ["place-dwnxg"]
      {"place-dwnxg", 0} -> ["place-chncl"]
      {"place-chncl", 0} -> ["place-tumnl"]
      {"place-tumnl", 0} -> ["place-bbsta"]
      {"place-bbsta", 0} -> ["place-masta"]
      {"place-masta", 0} -> ["place-rugg"]
      {"place-rugg", 0} -> ["place-rcmnl"]
      {"place-rcmnl", 0} -> ["place-jaksn"]
      {"place-jaksn", 0} -> ["place-sbmnl"]
      {"place-sbmnl", 0} -> ["place-grnst"]
      {"place-grnst", 0} -> ["place-forhl"]
      {"place-forhl", 0} -> []
      # Orange Line Northbound
      {"place-ogmnl", 1} -> []
      {"place-mlmnl", 1} -> ["place-ogmnl"]
      {"place-welln", 1} -> ["place-mlmnl"]
      {"place-astao", 1} -> ["place-welln"]
      {"place-sull", 1} -> ["place-astao"]
      {"place-ccmnl", 1} -> ["place-sull"]
      {"place-north", 1} -> ["place-ccmnl"]
      {"place-haecl", 1} -> ["place-north"]
      {"place-state", 1} -> ["place-haecl"]
      {"place-dwnxg", 1} -> ["place-state"]
      {"place-chncl", 1} -> ["place-dwnxg"]
      {"place-tumnl", 1} -> ["place-chncl"]
      {"place-bbsta", 1} -> ["place-tumnl"]
      {"place-masta", 1} -> ["place-bbsta"]
      {"place-rugg", 1} -> ["place-masta"]
      {"place-rcmnl", 1} -> ["place-rugg"]
      {"place-jaksn", 1} -> ["place-rcmnl"]
      {"place-sbmnl", 1} -> ["place-jaksn"]
      {"place-grnst", 1} -> ["place-sbmnl"]
      {"place-forhl", 1} -> ["place-grnst"]
      # Blue Line Southbound
      {"place-wondl", 0} -> ["place-rbmnl"]
      {"place-rbmnl", 0} -> ["place-bmmnl"]
      {"place-bmmnl", 0} -> ["place-sdmnl"]
      {"place-sdmnl", 0} -> ["place-orhte"]
      {"place-orhte", 0} -> ["place-wimnl"]
      {"place-wimnl", 0} -> ["place-aport"]
      {"place-aport", 0} -> ["place-mvbcl"]
      {"place-mvbcl", 0} -> ["place-aqucl"]
      {"place-aqucl", 0} -> ["place-state"]
      {"place-state", 0} -> ["place-gover"]
      {"place-gover", 0} -> ["place-bomnl"]
      {"place-bomnl", 0} -> []
      # Blue Line Northbound
      {"place-wondl", 0} -> []
      {"place-rbmnl", 0} -> ["place-wondl"]
      {"place-bmmnl", 0} -> ["place-rbmnl"]
      {"place-sdmnl", 0} -> ["place-bmmnl"]
      {"place-orhte", 0} -> ["place-sdmnl"]
      {"place-wimnl", 0} -> ["place-orhte"]
      {"place-aport", 0} -> ["place-wimnl"]
      {"place-mvbcl", 0} -> ["place-aport"]
      {"place-aqucl", 0} -> ["place-mvbcl"]
      {"place-state", 0} -> ["place-aqucl"]
      {"place-gover", 0} -> ["place-state"]
      {"place-bomnl", 0} -> ["place-gover"]
      _ -> []
    end
  end

  @spec direction_from_stations(String.t(), String.t()) :: :ambiguous | 0 | 1
  def direction_from_stations(origin, dest) do
    case {station_segment_and_ordinal(origin), station_segment_and_ordinal(dest)} do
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

  @type segment :: :red_alewife | :red_braintree | :red_ashmont
  defp station_segment_and_ordinal(station_id) do
    case station_id do
      # Red Line
      "place-alfcl" -> {:red_alewife, 0}
      "place-davis" -> {:red_alewife, 1}
      "place-portr" -> {:red_alewife, 2}
      "place-harsq" -> {:red_alewife, 3}
      "place-cntsq" -> {:red_alewife, 4}
      "place-knncl" -> {:red_alewife, 5}
      "place-chmnl" -> {:red_alewife, 6}
      "place-pktrm" -> {:red_alewife, 7}
      "place-dwnxg" -> {:red_alewife, 8}
      "place-sstat" -> {:red_alewife, 9}
      "place-brdwy" -> {:red_alewife, 10}
      "place-andrw" -> {:red_alewife, 11}
      "place-jfk" -> {:red_alewife, 12}
      "place-shmnl" -> {:red_ashmont, 0}
      "place-fldcr" -> {:red_ashmont, 1}
      "place-smmnl" -> {:red_ashmont, 2}
      "place-asmnl" -> {:red_ashmont, 3}
      "place-nqncy" -> {:red_braintree, 0}
      "place-wlsta" -> {:red_braintree, 1}
      "place-qnctr" -> {:red_braintree, 2}
      "place-qamnl" -> {:red_braintree, 3}
      "place-brntn" -> {:red_braintree, 4}
      # Orange Line
      "place-ogmnl" -> {:orange, 0}
      "place-mlmnl" -> {:orange, 1}
      "place-welln" -> {:orange, 2}
      "place-astao" -> {:orange, 3}
      "place-sull" -> {:orange, 4}
      "place-ccmnl" -> {:orange, 5}
      "place-north" -> {:orange, 6}
      "place-haecl" -> {:orange, 7}
      "place-state" -> {:orange, 8}
      "place-dwnxg" -> {:orange, 9}
      "place-chncl" -> {:orange, 10}
      "place-tumnl" -> {:orange, 11}
      "place-bbsta" -> {:orange, 12}
      "place-masta" -> {:orange, 13}
      "place-rugg" -> {:orange, 14}
      "place-rcmnl" -> {:orange, 15}
      "place-jaksn" -> {:orange, 16}
      "place-sbmnl" -> {:orange, 17}
      "place-grnst" -> {:orange, 18}
      "place-forhl" -> {:orange, 19}
      # Blue Line
      "place-wondl" -> {:blue, 0}
      "place-rbmnl" -> {:blue, 1}
      "place-bmmnl" -> {:blue, 2}
      "place-sdmnl" -> {:blue, 3}
      "place-orhte" -> {:blue, 4}
      "place-wimnl" -> {:blue, 5}
      "place-aport" -> {:blue, 6}
      "place-mvbcl" -> {:blue, 7}
      "place-aqucl" -> {:blue, 8}
      "place-state" -> {:blue, 9}
      "place-gover" -> {:blue, 10}
      "place-bomnl" -> {:blue, 11}
      _ -> nil
    end
  end
end
