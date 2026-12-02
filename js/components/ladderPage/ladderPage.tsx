/* eslint-disable jsx-a11y/no-static-element-interactions */
/* eslint-disable jsx-a11y/click-events-have-key-events */
import { LadderRungs } from "../../data/stations";
import { useVehicles } from "../../hooks/useVehicles";
import { RouteId } from "../../models/common";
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
const DEFAULT_BRANCH: BranchPickerSelection = 1;

export const LadderPage = ({ routeId }: { routeId: RouteId }): ReactElement => {
  const vehicles = useVehicles(routeId) ?? NO_VEHICLES;
  const [sideBarSelection, setSideBarSelection] =
    useState<SelectedVehicle | null>(null);
  const [branchPickerSelection, setBranchPickerSelection] =
    useState<BranchPickerSelection>(DEFAULT_BRANCH);
  const [searchQuery, setSearchQuery] = useState("");
  const [isOverflowing, setIsOverflowing] = useState(false);
  const [resizeTimeout, setResizeTimeout] = useState<ReturnType<
    typeof setTimeout
  > | null>(null);
  const laddersRef = useRef<HTMLDivElement>(null);
  const mainRef = useRef<HTMLElement>(null);
  const scrollContainerRef = useRef<HTMLDivElement>(null);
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
      console.log("EVENT: ON BRANCH PICKER SELECTION");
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
    if (!isOverflowing || !container) return;
    /* eslint-disable better-mutation/no-mutation */
    container.scrollLeft = (container.scrollWidth - container.clientWidth) / 2;
    centeredSelectionRef.current = DEFAULT_BRANCH;
    /* eslint-enable better-mutation/no-mutation */
    console.log("EVENT: ON BRANCH PICKER APPEAR");
    setBranchPickerSelection(DEFAULT_BRANCH);
  }, [isOverflowing]);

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
    if (!container) return;
    const branch = container.querySelector<HTMLElement>(
      `[data-branch="${branchPickerSelection}"]`,
    );
    if (!branch) return;

    console.log("EVENT: BRANCH SCROLL INTO VIEW");
    branch.scrollIntoView({
      behavior: "auto",
      inline: "center",
      block: resetVerticalScrollRef.current ? "start" : "nearest",
    });
    if (resetVerticalScrollRef.current) {
      [mainRef.current, scrollContainerRef.current, container].forEach(
        (scroller) => {
          if (scroller) {
            // eslint-disable-next-line better-mutation/no-mutation
            scroller.scrollTop = 0;
          }
        },
      );
      // eslint-disable-next-line better-mutation/no-mutation
      resetVerticalScrollRef.current = false;
    }
  }, [branchPickerSelection, branchPickerClick, sideBarOpen]);

  // Detect touch scroll and lock direction to starting axis by hiding overflow
  // on other axis
  // useEffect(() => {
  //   const el = laddersRef.current;
  //   if (!el) return;
  //   let start: { x: number; y: number } | null = null;

  //   /* eslint-disable better-mutation/no-mutation */
  //   const unlock = () => {
  //     console.log("--- unlock");
  //     el.style.overflowX = "";
  //     el.style.overflowY = "";
  //   };
  //   const onTouchStart = ({ touches }: TouchEvent) => {
  //     // console.log("ON TOUCH START");
  //     unlock();
  //     start = { x: touches[0].clientX, y: touches[0].clientY };
  //   };
  //   const onTouchMove = ({ touches }: TouchEvent) => {
  //     if (!start) return;
  //     const dx = Math.abs(touches[0].clientX - start.x);
  //     const dy = Math.abs(touches[0].clientY - start.y);
  //     if (dx + dy <= 5) {
  //       console.log("--- no overflow change");
  //       return;
  //     }
  //     if (dx > dy) {
  //       el.style.overflowY = "hidden";
  //       console.log("--- hide overflow Y");
  //     } else {
  //       el.style.overflowX = "hidden";
  //       console.log("--- hide overflow X");
  //     }
  //     start = null;
  //   };
  //   /* eslint-enable better-mutation/no-mutation */

  //   // Touches anywhere (e.g. the branch picker) end the previous lock
  //   document.addEventListener("touchstart", onTouchStart, { passive: true });
  //   document.addEventListener("touchmove", onTouchMove, { passive: true });
  //   el.addEventListener("scrollend", unlock);
  //   return () => {
  //     document.removeEventListener("touchstart", onTouchStart);
  //     document.removeEventListener("touchmove", onTouchMove);
  //     el.removeEventListener("scrollend", unlock);
  //   };
  // }, []);

  useEffect(() => {
    const container = laddersRef.current;
    const onChanging = (event: any) => {
      console.trace("scrollsnapchanging", event);
    };
    const onChanged = (event: any) => {
      console.trace("scrollsnapchanged", event);
    };

    container?.addEventListener("scrollsnapchanging", onChanging);
    container?.addEventListener("scrollsnapchange", onChanged);
    return () => {
      container?.removeEventListener("scrollsnapchanging", onChanging);
      container?.removeEventListener("scrollsnapchange", onChanged);
    };
  }, []);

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
      console.log("EVENT: UPDATE SELECTION");
      // Snapping only rests at the left edge, middle, or right edge, so the
      // scroll fraction maps directly to a branch, even when the outer
      // branches can't reach the center (e.g. when the ladders barely overflow)
      const maxScrollLeft = container.scrollWidth - container.clientWidth;
      console.log("  container.scrollWidth:", container.scrollWidth);
      console.log("  container.clientWidth:", container.clientWidth);
      console.log("  container.scrollLeft:", container.scrollLeft);

      if (maxScrollLeft <= 0 || branchCount === 0) return;

      const selection = Math.round(
        (container.scrollLeft / maxScrollLeft) * (branchCount - 1),
      );
      console.log("selection:", selection);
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

  return (
    <div className="relative flex flex-col flex-1 min-h-0 overflow-hidden [overflow-anchor:none]">
      {sideBarOpen && sideBarVehicle !== null ?
        <div
          className="absolute inset-0 z-modal-backdrop light:bg-black/[.48] dark:bg-black/60 md:hidden"
          onClick={() => {
            setSideBarSelection(null);
          }}
        />
      : null}
      <main
        ref={mainRef}
        className="dark:bg-ladder-background-dark light:bg-ladder-background-light flex grow flex-1 min-h-0 overflow-y-auto overflow-x-hidden justify-center"
      >
        {sideBarSelection !== null && sideBarVehicle !== null ?
          <SideBar
            searchedCar={sideBarSelection.searchedCar}
            vehicle={sideBarVehicle}
            close={close}
          />
        : null}
        <div
          ref={scrollContainerRef}
          data-testid="scroll-container"
          className={className([
            "relative flex transition-all duration-300 ease-in-out overflow-x-auto snap-x snap-mandatory w-full",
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
        </div>
      </main>
      {isOverflowing && (
        <div
          className="dark:bg-ladder-background-dark light:bg-ladder-background-light flex shrink-0 justify-center"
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
      )}
    </div>
  );
};
