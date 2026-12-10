import {
  DirectionalStopIds,
  KnownRouteId,
  LadderConfig,
  LadderRungs,
} from "../../data/stations";
import { CarId, DirectionId, RouteId } from "../../models/common";
import { Station } from "../../models/station";
import { Vehicle } from "../../models/vehicle";
import { StopStatus } from "../../models/vehiclePosition";
import { consistsEqual, remapLabel } from "../../util/consist";
import { className } from "../../util/dom";
import { BranchPickerSelection } from "./branchPicker";
import { Ladder, proportionBetweenLatLngs, StationId } from "rail-tech-ui";
import type { VehicleSelection } from "rail-tech-ui/dist/src/components/ladderPage/types";
import { RoutePatternId } from "rail-tech-ui/dist/src/models/route";
import type { TrainLoc } from "rail-tech-ui/dist/src/models/trainLocation";
import { ReactElement, Ref, useEffect } from "react";

const PROPORTIONAL_PROGRESS_THRESHOLD = 0.5;

type RoutePatternConfig = { color: string; letter: string };

const ROUTE_PATTERN_CONFIG: Readonly<
  Record<
    RouteId,
    Record<RoutePatternId, RoutePatternConfig | undefined> | undefined
  >
> = {
  Red: {
    "Red-1-0": {
      color: "branch-color-heavy-rail-ashmont",
      letter: "A",
    },
    "Red-1-1": {
      color: "branch-color-heavy-rail-ashmont",
      letter: "A",
    },
    // We started seeing `Red-A` the morning of 11/20/26 during a scheduled disruption.
    "Red-A-0": {
      color: "branch-color-heavy-rail-ashmont",
      letter: "A",
    },
    "Red-A-1": {
      color: "branch-color-heavy-rail-ashmont",
      letter: "A",
    },
    "Red-3-0": {
      color: "branch-color-heavy-rail-braintree",
      letter: "B",
    },
    "Red-3-1": {
      color: "branch-color-heavy-rail-braintree",
      letter: "B",
    },
  },
  Blue: {
    "Blue-6-0": {
      color: "branch-color-heavy-rail-blue-line",
      letter: "B",
    },
    "Blue-6-1": {
      color: "branch-color-heavy-rail-blue-line",
      letter: "B",
    },
  },
  Orange: {
    "Orange-3-0": {
      color: "branch-color-heavy-rail-orange-line",
      letter: "O",
    },
    "Orange-3-1": {
      color: "branch-color-heavy-rail-orange-line",
      letter: "O",
    },
  },
};

type RouteConfig = RoutePatternConfig & { interLadderStationIds: StationId[] };
const ROUTE_DEFAULTS: Readonly<Record<RouteId, RouteConfig | undefined>> = {
  Red: {
    color: "branch-color-heavy-rail-braintree",
    letter: "-",
    interLadderStationIds: ["place-jfk", "place-andrw"],
  },
  Blue: {
    color: "branch-color-heavy-rail-blue-line",
    letter: "B",
    interLadderStationIds: [],
  },
  Orange: {
    color: "branch-color-heavy-rail-orange-line",
    letter: "O",
    interLadderStationIds: [],
  },
};

const ROUTE_CONFIG_FALLBACK: RouteConfig = {
  color: "branch-color-heavy-rail-braintree",
  letter: "-",
  interLadderStationIds: [],
};

const getRoutePatternConfig = (
  routeId: RouteId,
  routePatternId?: RoutePatternId,
): RoutePatternConfig => {
  if (
    routePatternId !== undefined &&
    // It's possible to receive route patterns we aren't
    // familiar with during disruptions.
    ROUTE_PATTERN_CONFIG[routeId]?.[routePatternId] !== undefined
  ) {
    return ROUTE_PATTERN_CONFIG[routeId][routePatternId];
  }

  return ROUTE_DEFAULTS[routeId] ?? ROUTE_CONFIG_FALLBACK;
};

// Adapt Orbit's Station (uses `location`, no `shortName`) to rail-tech-ui's
// LadderStation shape (`latLng`, requires `shortName`).
// TODO: After we remove the old ladder, this can be simplified
const toLadderStation = (station: Station) => ({
  id: station.id,
  name: station.name,
  shortName: station.name,
  latLng: station.location,
  spacingRatio: station.spacingRatio,
  externalUrl: station.externalUrl,
  showDots: station.showDots,
  showName: station.showName,
  arrowLeft: station.arrowLeft,
  arrowRight: station.arrowRight,
});

// Transform an Orbit `Vehicle` to a TrainLoc that rail-tech-ui & Glides use
// TODO: After we remove the old ladder, we may be able to standardize on TrainLoc
const vehicleToTrainLoc = (vehicle: Vehicle): TrainLoc => {
  const vp = vehicle.vehiclePosition;
  return {
    consist: vp.cars,
    routeId: vp.routeId,
    // eslint-disable-next-line @typescript-eslint/no-unsafe-enum-assignment
    directionId: ladderDirectionIdFromVehicle(vehicle),
    ab: vp.cars.map(() => null),
    routePatternId: vehicle.tripUpdate?.routePatternId ?? undefined,
    stationId: vp.stationId,
    // eslint-disable-next-line @typescript-eslint/no-unsafe-enum-assignment
    stopStatus: vp.stopStatus,
    latLng: vp.position,
    heading: vp.heading,
    timestamp: vp.timestamp,
    trip: { scheduled: { revenue: vp.revenue }, manual: null },
  };
};

const directionIdFromVehicle = (vehicle: Vehicle): DirectionId | null => {
  const stopId = vehicle.vehiclePosition.stopId;
  const fixedDirectionForStop =
    (
      stopId !== null &&
      vehicle.vehiclePosition.stopStatus === StopStatus.StoppedAt
    ) ?
      DirectionalStopIds.get(stopId)
    : null;
  return fixedDirectionForStop ?? vehicle.vehiclePosition.directionId;
};

// Blue's GTFS direction 0 heads to Bowdoin (right side); rail-tech-ui uses 0 for the left side.
const ladderDirectionIdFromVehicle = (vehicle: Vehicle): DirectionId | null => {
  const directionId = directionIdFromVehicle(vehicle);
  return vehicle.vehiclePosition.routeId === "Blue" && directionId !== null ?
      1 - directionId
    : directionId;
};

// Tracks which vehicle is selected and which car within its consist was searched for
export type SelectedVehicle = {
  vehicleId: string | null;
  searchedCar?: CarId | null;
};

const matchingLadderRungsForVehicle = (
  vehicle: Vehicle,
  ladderRungsForRoute: LadderConfig[],
): LadderConfig | undefined => {
  const andrewLatLng = { latitude: 42.330154, longitude: -71.057655 };
  const jfkLatLng = { latitude: 42.320685, longitude: -71.052391 };
  const vp = vehicle.vehiclePosition;
  let matchingLadderRungs: LadderConfig | undefined;

  // Calculate the progress for vehicles in transit to Andrew or JFK where the Red Line
  //  branches and, if it exceeds a threshold, "jump" the vehicle to the next ladder rung
  if (
    vp.routeId === "Red" &&
    vp.position !== null &&
    vp.stopStatus === StopStatus.InTransitTo &&
    ((vp.stationId === "place-jfk" && vp.directionId === 0) ||
      (vp.stationId === "place-andrw" && vp.directionId === 1))
  ) {
    const origLatLng =
      vp.stationId === "place-andrw" ? jfkLatLng : andrewLatLng;
    const destLatLng =
      vp.stationId === "place-andrw" ? andrewLatLng : jfkLatLng;

    const prog = proportionBetweenLatLngs(origLatLng, destLatLng, vp.position);

    let branchIndex: number | undefined;
    if (prog < PROPORTIONAL_PROGRESS_THRESHOLD) {
      if (vp.stationId === "place-jfk") {
        branchIndex = 0;
      } else {
        // Vehicle in transit to Andrew, determine branch based on route pattern.
        const routePatternId = vehicle.tripUpdate?.routePatternId;
        if (routePatternId === "Red-1-0" || routePatternId === "Red-1-1") {
          // ashmont
          branchIndex = 1;
        } else if (
          routePatternId === "Red-3-0" ||
          routePatternId === "Red-3-1"
        ) {
          // braintree
          branchIndex = 2;
        }
      }
      // If prog is over the threshold (i.e. the vehicle has jumped), branchIndex will be undefined.
      // This is handled in ternary in the return statement below.
      matchingLadderRungs =
        branchIndex !== undefined ?
          ladderRungsForRoute[branchIndex]
        : undefined;
    }
  }

  // handles if vehicle is not in transit to Andrew/JFK, or it is but prog is null/over the threshold.
  return (
    matchingLadderRungs ??
    ladderRungsForRoute.find((rung) =>
      // Check if any station within the current rung array includes the VehiclePosition's stopId.
      rung.some((station) =>
        station.stop_ids?.some((stopId) => stopId === vp.stopId),
      ),
    )
  );
};

export const Ladders = ({
  routeId,
  sideBarSelection,
  setSideBarSelection,
  setBranchPickerSelection,
  vehicles,
  ref,
}: {
  routeId: KnownRouteId;
  sideBarSelection: SelectedVehicle | null;
  setSideBarSelection: (selection: SelectedVehicle | null) => void;
  setBranchPickerSelection: (selection: BranchPickerSelection) => void;
  vehicles: Vehicle[];
  ref?: Ref<HTMLDivElement>;
}): ReactElement => {
  const ladderRungsForRoute = LadderRungs[routeId];
  const vehiclesByBranch = vehicles.reduce(
    (accumulator, vehicle) => {
      const matchingLadderRungs = matchingLadderRungsForVehicle(
        vehicle,
        ladderRungsForRoute,
      );

      // find which LadderRungs contains a Station whose id matches the VehiclePosition's station
      if (matchingLadderRungs) {
        const vehiclesForLadderRungs = accumulator.get(matchingLadderRungs);
        vehiclesForLadderRungs?.push(vehicle);
      }
      return accumulator;
    },
    // initial map of {[rungs on the ladder]: VehiclePositions[]}
    new Map<LadderConfig, Vehicle[]>(
      ladderRungsForRoute.map((ladderRungs) => [ladderRungs, []]),
    ),
  );

  const onVehicleSelection = (
    selection: VehicleSelection,
    branch: BranchPickerSelection,
  ) => {
    const match = vehicles.find((vehicle) =>
      consistsEqual(
        vehicle.vehiclePosition.cars,
        selection.consist as string[],
      ),
    );
    if (match) {
      setBranchPickerSelection(branch);

      const sameVehicle =
        sideBarSelection !== null &&
        sideBarSelection.vehicleId !== null &&
        sideBarSelection.vehicleId === match.vehiclePosition.vehicleId;
      setSideBarSelection({
        vehicleId: match.vehiclePosition.vehicleId,
        searchedCar: sameVehicle ? sideBarSelection.searchedCar : undefined,
      });
    }
  };

  // Highlight the pill any time the sidebar is showing
  const selectedVehicle =
    sideBarSelection !== null ?
      (vehicles.find(
        (vehicle) =>
          vehicle.vehiclePosition.vehicleId === sideBarSelection.vehicleId,
      ) ?? null)
    : null;
  const selected = selectedVehicle?.vehiclePosition.cars ?? null;

  // A search can match a car on any branch, so select its branch to center it
  const searchedVehicleId =
    sideBarSelection?.searchedCar !== undefined ?
      sideBarSelection.vehicleId
    : null;
  const searchedBranch = Array.from(vehiclesByBranch.values()).findIndex(
    (branchVehicles) =>
      branchVehicles.some(
        (vehicle) => vehicle.vehiclePosition.vehicleId === searchedVehicleId,
      ),
  );
  useEffect(() => {
    if (searchedBranch >= 0) {
      setBranchPickerSelection(searchedBranch);
    }
  }, [searchedVehicleId, searchedBranch, setBranchPickerSelection]);

  return (
    <div
      ref={ref}
      data-testid="ladders-scroll-container-y"
      className={className([
        "border border-[#00ff00] border-8",
        "h-full w-full",
        // "relative flex z-0 h-full w-full",
        "overflow-y-auto",
        "overflow-x-hidden",
      ])}
    >
      <div
        data-testid="ladders-scroll-container-x"
        className={className([
          "border border-[#ff00ff] border-12",
          "relative flex z-0 h-fit w-full",
          "overflow-x-auto",
          "overflow-y-hidden",
          // proximity works much better than mandatory, but does sometimes leave scroll at points in between.
          // maybe changing the spacing/sizing will help that.
          // Or maybe there's some way to separate out the X and Y scrolling, maybe via two separate scroll containers?
          // "snap-x snap-proximity",
        ])}
      >
        <div
          className={className([
            "relative flex z-0",
            "min-h-fit",
            // "h-fit",
            // "overflow-auto",
            // "h-full",
            "justify-start",
            "border border-[#00ffff] border-2",
            sideBarSelection !== null ?
              "pl-80 scroll-pl-80 min-[2000px]:justify-center min-[2000px]:pl-0 min-[2000px]:scroll-pl-0"
            : routeId === "Red" ? "min-[1485px]:justify-center"
            : "min-[384px]:justify-center",
          ])}
        >
          {Array.from(vehiclesByBranch.entries()).map(
            ([ladderRungs, branchVehicles], index) => {
              const branch: BranchPickerSelection = index;

              const interLadderStationIds =
                ROUTE_DEFAULTS[routeId]?.interLadderStationIds ?? [];

              return (
                <div
                  key={index}
                  data-branch={branch}
                  data-testid={`ladder-branch-${branch}`}
                  // IMPORTANT: h-fit is what fixes the sizing of the ladders
                  className={className([
                    // "min-h-full",
                    "w-60",
                    "min-h-fit",
                    "self-stretch",
                    "mx-20 mt-28",
                    "border border-white",
                    "snap-center snap-always",
                  ])}
                >
                  <Ladder
                    trainsClickable
                    zoom={47}
                    labelMode="lead"
                    trainLocs={branchVehicles.map(vehicleToTrainLoc)}
                    stationSelection={null}
                    // rail-tech-ui also scrolls the pill vertically, so only do that
                    // for searches, not when clicking a pill
                    scrollToConsist={
                      sideBarSelection?.searchedCar !== undefined ?
                        selected
                      : null
                    }
                    onVehicleSelection={(selection) => {
                      onVehicleSelection(selection, branch);
                    }}
                    setStationSelection={() => undefined}
                    eastToWestStations={ladderRungs.map(toLadderStation)}
                    letterFn={(
                      routeId: RouteId,
                      routePatternId?: RoutePatternId,
                    ) => {
                      return getRoutePatternConfig(routeId, routePatternId)
                        .letter;
                    }}
                    routeColorFn={(
                      routeId: RouteId,
                      routePatternId?: RoutePatternId,
                    ) => {
                      return getRoutePatternConfig(routeId, routePatternId)
                        .color;
                    }}
                    labelRemap={(car: CarId) => remapLabel(car, routeId)}
                    getInitialPredictionsDirection={() => 0}
                    highlight={selected}
                    interLadderStationIds={interLadderStationIds}
                    trainHeightOptions={{ clampOffsets: false }}
                  />
                </div>
              );
            },
          )}
        </div>
      </div>
    </div>
  );
};
