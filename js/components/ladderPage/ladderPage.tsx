/* eslint-disable jsx-a11y/no-static-element-interactions */
/* eslint-disable jsx-a11y/click-events-have-key-events */
import { KnownRouteId, LadderRungs } from "../../data/stations";
import { useVehicles } from "../../hooks/useVehicles";
import { Vehicle } from "../../models/vehicle";
import { trackSideBarOpened } from "../../telemetry/trackingEvents";
import { className } from "../../util/dom";
import { BranchPicker, BranchPickerSelection } from "./branchPicker";
import { Ladders, SelectedVehicle } from "./ladder";
import { SearchBar, VehicleSearchMatch } from "./search";
import { SideBar } from "./sidebar";
import { ReactElement, useCallback, useEffect, useRef, useState } from "react";

// Without this: each render on L17 will create a new array, causing the useEffect on L49 to run every time
const NO_VEHICLES: Vehicle[] = [];

// Ashmont, the middle ladder
export const LadderPage = ({
  routeId,
}: {
  routeId: KnownRouteId;
}): ReactElement => {
  const defaultBranch: BranchPickerSelection = routeId === "Red" ? 1 : 0;
  const hasMultipleBranches = LadderRungs[routeId].length > 1;
  const vehicles = useVehicles(routeId) ?? NO_VEHICLES;
  const [sideBarSelection, setSideBarSelection] =
    useState<SelectedVehicle | null>(null);
  const [branchPickerSelection, setBranchPickerSelection] =
    useState<BranchPickerSelection>(defaultBranch);
  const [searchQuery, setSearchQuery] = useState("");
  const [isOverflowing, setIsOverflowing] = useState(false);
  const [resizeTimeout, setResizeTimeout] = useState<ReturnType<
    typeof setTimeout
  > | null>(null);
  const laddersRef = useRef<HTMLDivElement>(null);
  // Start true so the initial centering also starts at the top of the page
  const resetVerticalScrollRef = useRef(true);
  const centeredSelectionRef = useRef<BranchPickerSelection | null>(null);
  const [branchPickerClick, setBranchPickerClick] = useState(0);
  const sideBarOpen = sideBarSelection !== null;
  const prevSideBarOpenRef = useRef(sideBarOpen);

  const findVehicle = useCallback(
    (vehicleId: string | null): Vehicle | null =>
      vehicles.find(
        (vehicle) => vehicle.vehiclePosition.vehicleId === vehicleId,
      ) ?? null,
    [vehicles],
  );

  const openSideBar = useCallback(
    (selection: SelectedVehicle | null) => {
      if (selection !== null) {
        const vehicle = findVehicle(selection.vehicleId);
        if (vehicle !== null) {
          trackSideBarOpened({ vehicle });
        }
      }
      setSideBarSelection(selection);
    },
    [findVehicle, setSideBarSelection],
  );

  const close = useCallback(() => {
    setSideBarSelection(null);
    setSearchQuery("");
  }, [setSideBarSelection, setSearchQuery]);

  // Close sidebar on escape key
  const onEscape = useCallback(
    (event: KeyboardEvent) => {
      if (event.key === "Escape") {
        close();
      }
    },
    [close],
  );

  // Close sidebar on branch picker click
  const onBranchPickerSelection = useCallback(
    (selection: BranchPickerSelection) => {
      close();
      // eslint-disable-next-line better-mutation/no-mutation
      resetVerticalScrollRef.current = true;
      setBranchPickerSelection(selection);
      // increment to signal we should scroll to top
      setBranchPickerClick((click) => click + 1);
    },
    [close],
  );

  useEffect(() => {
    document.addEventListener("keydown", onEscape, false);

    return () => {
      document.removeEventListener("keydown", onEscape, false);
    };
  }, [onEscape]);

  useEffect(() => {
    const el = laddersRef.current;
    if (!el) return;
    const check = () => {
      console.log("is overflowing:", el.scrollWidth > el.clientWidth);
      setIsOverflowing(el.scrollWidth > el.clientWidth);
    };

    const onResize = () => {
      setResizeTimeout((currentTimeout) => {
        if (currentTimeout !== null) {
          clearTimeout(currentTimeout);
        }
        return setTimeout(check, 100);
      });
    };

    check();
    window.addEventListener("resize", onResize);

    return () => {
      window.removeEventListener("resize", onResize);
    };
  }, [setResizeTimeout]);

  useEffect(() => {
    return () => {
      if (resizeTimeout !== null) {
        clearTimeout(resizeTimeout);
      }
    };
  }, [resizeTimeout]);

  // Whenever the branch picker appears, select and center Ashmont
  useEffect(() => {
    const container = laddersRef.current;
    if (!hasMultipleBranches || !isOverflowing || !container) return;
    /* eslint-disable better-mutation/no-mutation */
    container.scrollLeft = (container.scrollWidth - container.clientWidth) / 2;
    centeredSelectionRef.current = defaultBranch;
    /* eslint-enable better-mutation/no-mutation */
    setBranchPickerSelection(defaultBranch);
  }, [isOverflowing, hasMultipleBranches, defaultBranch]);

  // Center the selected branch's ladder whenever the selection changes
  useEffect(() => {
    // Swiping or the picker appearing already centered this branch;
    // re-centering would jump vertically
    const alreadyCentered =
      centeredSelectionRef.current === branchPickerSelection;
    const sideBarToggled = prevSideBarOpenRef.current !== sideBarOpen;
    /* eslint-disable better-mutation/no-mutation */
    centeredSelectionRef.current = null;
    prevSideBarOpenRef.current = sideBarOpen;
    /* eslint-enable better-mutation/no-mutation */
    if (alreadyCentered && !resetVerticalScrollRef.current && !sideBarToggled) {
      return;
    }
    const container = laddersRef.current;
    if (!container || !hasMultipleBranches) return;
    const branch = container.querySelector<HTMLElement>(
      `[data-branch="${branchPickerSelection}"]`,
    );
    if (!branch) return;

    if (resetVerticalScrollRef.current) {
      branch.scrollIntoView({
        behavior: "auto",
        inline: "center",
        block: "start",
      });
      // eslint-disable-next-line better-mutation/no-mutation
      container.scrollTop = 0;
      // eslint-disable-next-line better-mutation/no-mutation
      resetVerticalScrollRef.current = false;
    } else {
      // scrollIntoView could also scroll vertically, so only scroll horizontally
      // eslint-disable-next-line better-mutation/no-mutation
      container.scrollLeft =
        branch.offsetLeft - (container.clientWidth - branch.offsetWidth) / 2;
    }
  }, [
    branchPickerSelection,
    branchPickerClick,
    sideBarOpen,
    hasMultipleBranches,
  ]);

  useEffect(() => {
    const container = laddersRef.current;
    if (!container) return;

    let timeout: ReturnType<typeof setTimeout>;
    // Renders one ladder per set of rungs
    const branchCount = LadderRungs[routeId].length;

    const updateSelection = () => {
      // The sidebar's scroll padding shifts rest positions, so the scroll
      // fraction no longer maps to a branch
      if (sideBarOpen) return;
      // Snapping only rests at the left edge, middle, or right edge, so the
      // scroll fraction maps directly to a branch, even when the outer
      // branches can't reach the center (e.g. when the ladders barely overflow)
      const maxScrollLeft = container.scrollWidth - container.clientWidth;
      if (maxScrollLeft <= 0 || branchCount === 0) return;

      const selection = Math.round(
        (container.scrollLeft / maxScrollLeft) * (branchCount - 1),
      );
      // eslint-disable-next-line better-mutation/no-mutation
      centeredSelectionRef.current = selection;
      setBranchPickerSelection(selection);
    };

    const onScroll = () => {
      clearTimeout(timeout);
      // eslint-disable-next-line better-mutation/no-mutation
      timeout = setTimeout(updateSelection, 120);
    };

    container.addEventListener("scroll", onScroll, { passive: true });
    return () => {
      container.removeEventListener("scroll", onScroll);
      clearTimeout(timeout);
    };
  }, [routeId, sideBarOpen]);

  const onSearchMatch = useCallback(
    (match: VehicleSearchMatch): boolean => {
      openSideBar({
        vehicleId: match.vehicle.vehiclePosition.vehicleId,
        searchedCar: match.matchedCar,
      });
      return true;
    },
    [openSideBar],
  );

  const onSearchCleared = useCallback(() => {
    setSideBarSelection((selection) => {
      if (selection?.searchedCar === undefined) {
        return selection;
      }

      return { vehicleId: selection.vehicleId };
    });
  }, [setSideBarSelection]);

  const onQueryChange = useCallback(
    (query: string) => {
      setSearchQuery(query);
      setSideBarSelection(null);
    },
    [setSearchQuery, setSideBarSelection],
  );

  const openSideBarFromLadder = useCallback(
    (selection: SelectedVehicle | null) => {
      const selectedVehicle =
        selection === null ? null : findVehicle(selection.vehicleId);
      if (!selectedVehicle?.vehiclePosition.cars.includes(searchQuery)) {
        setSearchQuery("");
      }
      openSideBar(selection);
    },
    [openSideBar, setSearchQuery, searchQuery, findVehicle],
  );

  const sideBarVehicle =
    sideBarSelection === null ? null : findVehicle(sideBarSelection.vehicleId);

  // console.log("show pickers?", hasMultipleBranches && isOverflowing);

  return (
    // <div className="relative flex flex-col flex-1 min-h-0 overflow-hidden [overflow-anchor:none]">
    /* {sideBarOpen && sideBarVehicle !== null ?
        <div
          className="absolute inset-0 z-modal-backdrop light:bg-black/[.48] dark:bg-black/60 md:hidden"
          onClick={() => {
            setSideBarSelection(null);
          }}
        />
      : null} */
    <main
      className={className([
        "dark:bg-ladder-background-dark light:bg-ladder-background-light",
        // This makes the <main> element extend to bottom of viewport, and it
        // then becomes the scroll container. Is that what we want?
        // Nevermind - This also truncates the individual ladders, which is part of the original problem.
        // NOTE: Setting relative here is important because it means the absolute positioning
        // of the SideBar is relative to this element, instead of to the containing block.
        "relative",
        "flex grow flex-1 min-h-0 justify-center overflow-hidden",
        "border border-[#ff00ff] border-1",
      ])}
    >
      {sideBarSelection !== null && sideBarVehicle !== null ?
        <SideBar
          searchedCar={sideBarSelection.searchedCar}
          vehicle={sideBarVehicle}
          close={close}
        />
      : null}
      <div
        // Ladder content container
        className={className([
          "border border-[#ff0000] border-4",
          "relative transition-all duration-300 ease-in-out w-full",
          // "flex flex-col justify-end items-center",
        ])}
        // Close sidebar when clicking anywhere in the background
        onClick={close}
      >
        <SearchBar
          vehicles={vehicles}
          query={searchQuery}
          onSearchMatch={onSearchMatch}
          onSearchCleared={onSearchCleared}
          onQueryChange={onQueryChange}
        />
        <Ladders
          ref={laddersRef}
          routeId={routeId}
          vehicles={vehicles}
          setSideBarSelection={openSideBarFromLadder}
          setBranchPickerSelection={setBranchPickerSelection}
          sideBarSelection={sideBarSelection}
        />
        {/* {hasMultipleBranches && isOverflowing && (
            <div
              className={className([
                "absolute bottom-0 mx-auto",
                "dark:bg-ladder-background-dark light:bg-ladder-background-light",
                // "flex shrink-0 justify-center",
                "border border-white",
              ])}
              data-testid="branch-picker-container"
              onClick={(event) => {
                if (event.target === event.currentTarget) {
                  close();
                }
              }}
            >
              <BranchPicker
                route={routeId}
                selection={branchPickerSelection}
                setSelection={onBranchPickerSelection}
              />
            </div>
          )} */}
      </div>
    </main>
    // </div>
  );
};
