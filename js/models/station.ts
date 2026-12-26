import type { LatLng } from "rail-tech-ui";

export type Station = {
  id?: string;
  stop_ids?: string[];
  name?: string;
  ocs_station_name?: string;
  spacingRatio: number;
  location: LatLng;

  // set on terminals to provide a link to the trainsheet
  externalUrl?: string;

  showName?: boolean;
  showDots?: boolean;
  arrowLeft?: "up" | "down";
  arrowRight?: "up" | "down";
};
