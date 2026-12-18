import { Vehicle } from "../models/vehicle";

export const ocsRouteName = (vehicle: Vehicle): string =>
  vehicle.vehiclePosition.routeId.toUpperCase();
