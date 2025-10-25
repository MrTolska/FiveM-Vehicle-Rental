# VX Airport Car Rental

A simple FiveM script that allows players to rent vehicles at the airport with an NPC and integrates with **qbx_vehiclekeys** for key management.

**Features:**
- NPC spawns at a configured location to rent cars.
- Charges players automatically (cash or bank) when renting.
- Grants vehicle keys via `qbx_vehiclekeys`.
- Discord logging for rentals (optional via webhook).
- Notifications for successful rental or errors.
- Fully configurable ped, vehicle, spawn location, price, and target options.

**Installation:**
1. Place the script in your resources folder.
2. Add to your `server.cfg`:
```txt
ensure vx_airportrental
