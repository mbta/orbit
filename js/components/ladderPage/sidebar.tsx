import {
  formatStationName,
  gtfsIdToDisplayName,
  LadderRungs,
} from "../../data/stations";
import { dateTimeFormat } from "../../dateTime";
import { CarId } from "../../models/common";
import { ocsRouteName } from "../../models/ocs";
import { estimatedArrival } from "../../models/tripUpdate";
import { lateForNext, latestOcsUpdatedAt, Vehicle } from "../../models/vehicle";
import { StopStatus } from "../../models/vehiclePosition";
import { getColorSchemeSetting } from "../../util/colorScheme";
import { remapLabels, reorder } from "../../util/consist";
import { className } from "../../util/dom";
import { isFeatureEnabled } from "../../util/featureFlags";
import { getMetaContent } from "../../util/metadata";
import { TrainThemes } from "./trainTheme";
import { DateTime } from "luxon";
import { ReactElement, useState } from "react";

export const SideBar = ({
  searchedCar,
  vehicle,
  close,
}: {
  searchedCar?: CarId | null;
  vehicle: Vehicle;
  close: () => void;
}): ReactElement => {
  const colorScheme = getColorSchemeSetting();

  return (
    <aside className="absolute inset-y-0 h-auto min-w-[320px] z-modal-backdrop flex flex-col left-0 w-80 light:bg-drawer-background-light light:text-text-primary-light dark:bg-drawer-background-dark dark:text-text-primary-dark transition-transform duration-300 ease-in-out animate-slide-in-from-left">
      <SideBarHeader vehicle={vehicle} />
      <button
        className="absolute m-3 pt-2 top-0 right-0 h-4 w-4 hover:fill-slate-700"
        onClick={close}
      >
        <img
          src="/images/close.svg"
          alt="Close"
          style={{
            filter: colorScheme === "light" ? "invert(0.4)" : "invert(1)",
          }}
        />
      </button>
      <div className="h-full w-auto">
        <CurrentLocation vehicle={vehicle} />
        <CurrentTrip vehicle={vehicle} />
        <Consist vehicle={vehicle} searchedCar={searchedCar ?? null} />
        <NextTrip vehicle={vehicle} />
        {isFeatureEnabled("ladder_sidebar_export") ?
          <VehicleCopyButton
            key={vehicle.vehiclePosition.vehicleId}
            vehicle={vehicle}
          />
        : null}
      </div>
      <LastOcsUpdated vehicle={vehicle} />
    </aside>
  );
};

const processVehicleConsist = (
  vehicle: Vehicle,
): {
  consist: CarId[];
  processedConsist: CarId[];
  leadCarIndex: number;
} => {
  const vp = vehicle.vehiclePosition;
  const consist: CarId[] = reorder(vp.label, vp.cars, vp.directionId);
  const processedConsist = remapLabels(consist, vp.routeId);
  const leadCarIndex = vp.directionId === 0 ? 0 : vp.cars.length - 1;
  return { consist, processedConsist, leadCarIndex };
};

const headerSymbol = (vehicle: Vehicle) => {
  if (vehicle.vehiclePosition.routeId === "Blue") return "B";
  if (vehicle.vehiclePosition.routeId === "Orange") return "O";
  const routePatternId = vehicle.tripUpdate?.routePatternId;
  if (routePatternId) {
    if (["Red-1-0", "Red-1-1"].includes(routePatternId)) return "A";
    if (["Red-3-0", "Red-3-1"].includes(routePatternId)) return "B";
  }
  // Check for Ashmont stopId's. Fall back to Braintree if routePatternId is not recognized;
  for (const station of LadderRungs.Red[1]) {
    if (station.stop_ids?.includes(vehicle.vehiclePosition.stopId ?? "")) {
      return "A";
    }
  }
  return "B";
};

const SideBarHeader = ({ vehicle }: { vehicle: Vehicle }) => {
  const { processedConsist, leadCarIndex } = processVehicleConsist(vehicle);
  const current = vehicle.ocsTrips.current;
  const symbol = headerSymbol(vehicle);
  const theme =
    !vehicle.vehiclePosition.revenue ? TrainThemes.gray
    : vehicle.vehiclePosition.routeId === "Blue" ? TrainThemes.blue
    : vehicle.vehiclePosition.routeId === "Orange" ? TrainThemes.orange
    : symbol === "A" ? TrainThemes.ashmont
    : TrainThemes.braintree;
  return (
    <section className="pb-3 border-b-2 light:border-drawer-border-light dark:border-drawer-border-dark">
      <div className={className([theme.backgroundColor, "h-2 w-full"])} />
      <div className="px-4 pt-2 text-md">
        <div className="flex items-center gap-2">
          <span
            className={className([
              "flex items-center justify-center w-6 h-6 rounded-full font-bold text-base light:text-white dark:text-slate-800",
              theme.backgroundColor,
            ])}
          >
            {symbol}
          </span>
          <div>{processedConsist[leadCarIndex]}</div>
        </div>
        <div>
          {current?.scheduledDeparture ?
            dateTimeFormat(current.scheduledDeparture, "service")
          : "--"}{" "}
          <Offset value={vehicle.ocsTrips.current?.offset} />
          Sched
        </div>
      </div>
    </section>
  );
};

const SectionHeader = ({ title }: { title: string }) => {
  return (
    <div className="light:bg-card-header-light dark:bg-card-header-dark">
      <h2 className="mx-3 text-xs">{title}</h2>
    </div>
  );
};

const Consist = ({
  vehicle,
  searchedCar,
}: {
  vehicle: Vehicle;
  searchedCar: CarId | null;
}) => {
  const { consist, processedConsist, leadCarIndex } =
    processVehicleConsist(vehicle);
  const ocsHost = getMetaContent("ocsHost");
  const routeName = ocsRouteName(vehicle.vehiclePosition.routeId);

  return (
    <section className="mt-3 mx-2 flex flex-col rounded-lg overflow-hidden border light:border-card-border-light dark:border-card-border-dark">
      <SectionHeader title="Cars" />
      <div className="light:bg-card-background-light dark:bg-card-background-dark">
        <div className="mt-1 px-3 flex">
          {processedConsist.map((label, index) => {
            const isLeadCar = index === leadCarIndex;
            const isSearchMatch =
              searchedCar !== null && consist[index] === searchedCar;

            return (
              <div
                key={index}
                className={className([
                  "mr-1",
                  isLeadCar ? "font-bold text-2xl" : "pt-1.5",
                  isSearchMatch ?
                    // TODO: use ladder search result specific theming when design tokens from Figma are available
                    "light:bg-slate-700 light:text-glides-gray-200 dark:bg-slate-200 dark:text-slate-700"
                  : "",
                ])}
              >
                {label}
              </div>
            );
          })}
        </div>
        {ocsHost && (
          <a
            href={`http://${ocsHost}/Train/sched_trip.php?transitline=${routeName}%20LINE&train=${processedConsist[leadCarIndex]}`}
            target="_blank"
            className="hidden mt-1 mb-4 w-fit px-6 py-2 md:flex flex-row items-center justify-center gap-2 border light:bg-button-tertiary-background-light light:border-button-tertiary-border-light dark:bg-button-tertiary-background-dark dark:border-button-tertiary-border-dark mx-auto rounded-lg"
            rel="noreferrer"
          >
            <span
              aria-hidden="true"
              className="h-4 w-4 shrink-0 light:bg-button-tertiary-text-light dark:bg-button-tertiary-text-dark mask-[url('/images/network.svg')] [-webkit-mask-image:url('/images/network.svg')] mask-center [-webkit-mask-position:center] mask-no-repeat [-webkit-mask-repeat:no-repeat] mask-contain [-webkit-mask-size:contain]"
            />
            <span className="light:text-button-tertiary-text-light dark:text-button-tertiary-text-dark text-xs font-bold">
              See Cars&rsquo; History
            </span>
          </a>
        )}
      </div>
    </section>
  );
};

const CurrentLocation = ({ vehicle }: { vehicle: Vehicle }) => {
  return (
    <section
      className="mt-3 mx-2 rounded-lg overflow-hidden border light:border-card-border-light dark:border-card-border-dark"
      data-testid="current-location-section"
    >
      <SectionHeader title="Current Location" />
      <div className="light:bg-card-background-light dark:bg-card-background-dark flex justify-between">
        <div className="flex justify-between mx-3 text-base pt-2 pb-2">
          {vehicle.vehiclePosition.stopStatus === StopStatus.StoppedAt ?
            "Boarding at"
          : "Next stop"}
          &nbsp;
          <span className="font-bold">
            {gtfsIdToDisplayName(
              vehicle.vehiclePosition.stationId,
              vehicle.vehiclePosition.routeId,
            ) ?? "--"}
          </span>
        </div>
      </div>
    </section>
  );
};
const StationDisplay = ({
  scheduled,
  updated,
}: {
  scheduled: string | null;
  updated?: string | null;
}) => {
  const scheduledFormatted = formatStationName(scheduled);
  const updatedFormatted = formatStationName(updated);
  return scheduledFormatted && updatedFormatted ?
      <span>
        <span className="line-through">{scheduledFormatted}</span>{" "}
        <span>{updatedFormatted}</span>
      </span>
    : <span>{scheduledFormatted ?? updatedFormatted ?? "--"}</span>;
};

const CurrentTrip = ({ vehicle }: { vehicle: Vehicle }) => {
  const current = vehicle.ocsTrips.current;
  const estArrival: DateTime | null = estimatedArrival(vehicle);

  return (
    <section className="mt-3 mx-2 rounded-lg overflow-hidden border light:border-card-border-light dark:border-card-border-dark">
      <SectionHeader title="Current Trip" />
      <div className="light:bg-card-background-light dark:bg-card-background-dark flex justify-between pt-1.5 pb-1.5">
        <div className="flex flex-col justify-between mx-2">
          <span>
            Departed{" "}
            <StationDisplay
              scheduled={current?.originStation ?? null}
              updated={current?.originStationUpdated}
            />
          </span>
          <span className="mt-2">
            Arriving at{" "}
            <StationDisplay
              scheduled={current?.destinationStation ?? null}
              updated={current?.destinationStationUpdated}
            />
          </span>
        </div>
        <div className="flex flex-col justify-between font-bold pr-3">
          <span>
            {current?.actualDeparture ?
              dateTimeFormat(current.actualDeparture, "service")
            : "--"}
          </span>
          <span>
            {estArrival ? dateTimeFormat(estArrival, "service") : "--"}
          </span>
        </div>
      </div>
    </section>
  );
};

const NextTrip = ({ vehicle }: { vehicle: Vehicle }) => {
  const current = vehicle.ocsTrips.current;
  const currTripDest =
    current?.destinationStationUpdated ?? current?.destinationStation ?? null;

  const next =
    vehicle.ocsTrips.next.length === 0 ? null : vehicle.ocsTrips.next[0];
  const nextTripOrig =
    next?.originStationUpdated ?? next?.originStation ?? null;
  const nextTripDest =
    next?.destinationStationUpdated ?? next?.destinationStation ?? null;

  const stationsMatch = currTripDest === nextTripOrig;
  const nextDepMin = lateForNext(vehicle);
  const showLateBox = nextDepMin !== null && nextDepMin >= 1;

  return (
    <div className="mt-4 border-t-2 light:border-drawer-border-light dark:border-drawer-border-dark">
      <section
        className="mt-4 mx-2 border light:border-card-border-light dark:border-card-border-dark rounded-lg overflow-hidden"
        data-testid="next-trip-section"
      >
        <div className="">
          <SectionHeader title="Next Trip" />
          <div className="light:bg-card-background-light dark:bg-card-background-dark">
            <div className="flex pt-1">
              <div className="flex flex-col mx-3 mb-2 justify-between">
                {current && !current.nextUid ?
                  <span>None</span>
                : <>
                    <span className="mb-1">
                      {nextTripOrig === null && nextTripDest === null ?
                        "--"
                      : <>
                          <StationDisplay
                            scheduled={next?.originStation ?? null}
                            updated={next?.originStationUpdated}
                          />{" "}
                          to{" "}
                          <StationDisplay
                            scheduled={next?.destinationStation ?? null}
                            updated={next?.destinationStationUpdated}
                          />
                        </>
                      }
                    </span>
                    <span>
                      {next?.scheduledDeparture ?
                        `${dateTimeFormat(next.scheduledDeparture, "service")} Sched`
                      : "--"}
                    </span>
                  </>
                }
              </div>
            </div>
            {showLateBox && stationsMatch && (
              <div className="pb-2">
                <Late
                  arrivingLate={nextDepMin}
                  arrivingLateText={"next trip's departure time."}
                />
              </div>
            )}
          </div>
        </div>
      </section>
    </div>
  );
};

const Offset = ({ value }: { value: number | null | undefined }) => {
  if (value === null || value == undefined || value === 0) {
    return null;
  }

  return "(" + (value > 0 ? `+${value}` : value.toString()) + ") ";
};

const Late = ({
  arrivingLate,
  arrivingLateText,
}: {
  arrivingLate: number | null;
  arrivingLateText: string | null;
}) => {
  return (
    <div className="mx-2 light:bg-error-state-warning-bg-light dark:bg-error-state-warning-bg-dark rounded-lg italic p-2">
      <div className="flex">
        <div className="mt-0.5 pr-1.5">
          <span
            aria-hidden="true"
            className="block h-3 w-3 shrink-0 translate-y-0.5 bg-error-state-warning-dark mask-[url('/images/warning-triangle.svg')] [-webkit-mask-image:url('/images/warning-triangle.svg')] mask-center [-webkit-mask-position:center] mask-no-repeat [-webkit-mask-repeat:no-repeat] mask-contain [-webkit-mask-size:contain]"
          />
        </div>
        <div className="flex-1">
          {arrivingLate && (
            <p>
              Arriving{" "}
              <span className="font-bold">
                {formatDelta(arrivingLate)} min{" "}
                {arrivingLate >= 0 ? "later" : "earlier"}
              </span>{" "}
              than {arrivingLateText}
            </p>
          )}
        </div>
      </div>
    </div>
  );
};

const formatDelta = (min: number) => {
  return Math.abs(Math.floor(min));
};

const VehicleCopyButton = ({ vehicle }: { vehicle: Vehicle }) => {
  const [copied, setCopied] = useState(false);
  const onCopy = (vehicle: Vehicle) => {
    const data = {
      copiedAt: new Date().toISOString(),
      vehicle,
    };
    const json = JSON.stringify(data, null, 4);
    // We use `void` operator here to explicitly ignore the result of the
    // writeText promise.
    void window.navigator.clipboard.writeText(json);
    setCopied(true);
  };

  return (
    <button
      className="absolute mb-6 mr-5 bottom-0 right-0 h-6 w-6 hover:fill-slate-700"
      title="Copy vehicle data (debug)"
      onClick={() => {
        onCopy(vehicle);
      }}
    >
      <img
        className="m-1 h-6 w-6 transition-opacity"
        src={
          copied ?
            "/images/clipboard-green-check.svg"
          : "/images/clipboard-gray.svg"
        }
        alt="Copy vehicle data (debug)"
      />
    </button>
  );
};

const LastOcsUpdated = ({ vehicle }: { vehicle: Vehicle }) => {
  const updatedAt = latestOcsUpdatedAt(vehicle);
  if (updatedAt !== null) {
    return (
      <div className="mb-6 ml-5">
        <span className="text-gray-400 text-xs italic">
          {`Last updated from OCS trainsheets at ${dateTimeFormat(updatedAt, "wall")}`}
        </span>
      </div>
    );
  }
  return null;
};
