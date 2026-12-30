# Esan Ride: Design Spec

**Date:** 28 December 2026
**Status:** Waiting for owner review
**Based on:** `Esan-Ride-Project-Summary.md`. Where the two differ, this file wins.

## 1. Goal

A live phone directory with a map for Attock. Customers find a rickshaw, bike, loader rickshaw, home-shifting, car or Suzuki Bolan (Carry Daba) driver and call directly.

**Success means:**

- Demo: the full customer, driver and admin flow can be shown on an Android phone with made-up data and no server.
- Private test: about 18 real drivers are listed, and a parked driver who is Available stays "Live now".

**Not included:** booking, in-app payment, fares, ads, Featured spots, document (CNIC/licence) uploads, iPhone, ranking by answered calls, SMS verification.

## 2. Agreed decisions

- Supabase free plan. MySQL/MariaDB with PHP is the fallback.
- One Flutter app, Android first, with customer, driver and admin screens. No separate admin website.
- Sample-data demo first, then the same app connects to Supabase.
- No PostGIS: the phone sorts the driver list by distance.
- Admin switches each service on or off by hand.
- Customers browse and call without giving a phone number.

**Assumptions to confirm:**

- Urdu is the default language, with an English switch.
- One driver has one vehicle, even if he offers several services.
- "Esan Ride" stays as the working name.

## 3. Structure

| Part | Job |
|---|---|
| Screens | Show data and take input. Never talk to Supabase directly |
| `Repository` interface | The one layer between screens and data |
| `DemoRepository` | Made-up drivers held in memory. Resets on restart |
| `SupabaseRepository` | Real data. Added in phase 2 |
| Location service | Sends the driver's location while Available. Phase 2 |

A build setting chooses demo or Supabase. Demo builds show a permanent "DEMO" label.

## 4. Screens

### Customer (opens by default)

Bottom tabs: **Home**, **My calls** and **Profile** (language, driver and admin access).

1. **Home:** the enabled services with their drawings, language switch, and a link to driver/admin login.
2. **Driver list:** uses phone location, or a chosen stop if location is refused. Has a map view.
   - Order: live drivers first, then nearest. Offline drivers use their stop's position.
   - Labels: "Live now, updated X min ago" or "Usually at [stop], [timings]".
   - Rickshaw, bike, car and Bolan have no filters.
   - Loader filters: load capacity, open/covered, helper.
   - Shifting filters: vehicle type, number of helpers, packing.
   - Refreshes on opening, on pull-down, and every 60 seconds while visible.
3. **Driver details:** photos, plate, service details, rating, **Call** and **Report**.
   There is no booking button or fare estimate; it says to agree the fare by phone.
4. **My calls:** the last 20 drivers called, saved only on this phone. A driver no longer listed cannot be called from here.
5. **Follow-up:** the next time the app opens at least 30 minutes after a call tap, it asks once, "Did you get the ride?" or "Did the job get done?". A rating is optional.

A phone number is asked for only with a rating or report. It is not verified, and the form says why it is needed.

### Driver

Login, a large **Available / Busy** switch, and his own listing (read only; admin makes changes).

### Admin

- Add, edit, approve or hide drivers, taking photos with the camera and stop position by GPS
- Create or reset a driver's login
- Manage stops and switch services on or off
- See complaints and mark them resolved

A driver cannot be approved until the signed consent date is filled in.

## 5. Live location

- While Available, the phone sends its position every 2 minutes, **whether or not it has moved**.
- A driver is live only if he is Available and the server heard from him in the last 5 minutes. Server time decides.
- Android shows a permanent notification while sharing. Busy or logout stops sharing.
- Only the latest position is stored.
- 100 drivers for 10 hours makes about 30,000 updates a day.
- **Known limit:** some phones stop background apps. Phase 2 starts by testing this on real drivers' phones.

## 6. Data

| Table | Main fields |
|---|---|
| `cities` | name (Urdu, English), centre position |
| `service_types` | code, name (Urdu, English), enabled |
| `stops` | city, name (Urdu, English), position |
| `drivers` | city, stop, login, name, phone, plate, photo, vehicle photo, start and end time, status (pending, approved, hidden), consent date |
| `driver_services` | driver, service, details (JSON) |
| `driver_locations` | driver, position, available, last seen |
| `call_taps` | driver, service, anonymous user, time |
| `feedback` | call tap, got the ride, rating, comment, phone |
| `complaints` | driver, phone, message, status, time |
| `admins` | login |

Service details:

- Rickshaw: seats
- Bike (passenger rides only, one passenger): helmet for the passenger
- Loader: capacity in kg, open/covered, helper
- Car and Suzuki Bolan: seats
- Shifting: vehicle type, size, helpers, packing, areas covered

## 7. Security and privacy

- Database access rules are on for every table.
- Customers read drivers through one database function. It returns approved drivers in enabled services and public fields only.
- A driver's position is returned **only while he is live**.
- Customers use Supabase anonymous login, so feedback must match that user's own call tap.
- Drivers log in with phone number and a PIN of at least 6 digits, set by an admin. Public sign-up is off. Accounts are created by a server function, so the master key is never in the app.
- Drivers can change only their own availability and position.
- Only admins can read complaints and customer phone numbers.
- CNIC and licence are checked in person and never uploaded in this version.

## 8. When things go wrong

| Problem | What happens |
|---|---|
| No internet, customer | Shows the last saved list with its time. Nobody is shown as live. Call still works |
| No internet, driver | Shows "Not visible to customers" and keeps retrying |
| Location refused, customer | Asks him to pick a stop |
| Location refused, driver | Cannot go Available; explains why |
| No drivers found | Says so and offers to clear filters |
| Call tap cannot be logged | The dialer opens anyway |
| Dialer cannot open | Shows the number to copy |

## 9. Demo rules

- All drivers, plates and photos are made up. Stop positions are approximate.
- **Call shows a "demo only" message instead of dialling**, because a made-up number could belong to a real person.
- Driver and admin screens open without a password.
- The map needs a Google Maps key and billing account. Without a key, the map button is hidden and the list still works.

## 10. Backups

A script on the owner's computer saves a daily copy of the database and photos. One restore must be tested before real drivers are added.

## 11. Testing

- Automatic: sorting, live/offline rule, filters, saved list, and the main customer flow in Urdu and English.
- Phase 2: access rules tested as customer, driver and admin, including attempts to read private data.
- By hand: Urdu right-to-left layout, and 2 hours of parked live sharing on real phones.

## 12. Phases

1. **Demo:** all screens on `DemoRepository`. Gets its own implementation plan first.
2. **Private test:** Supabase, logins, live location, photos and backups. Gets its own plan after the demo is accepted. Real drivers join only after the lawyer has been asked.
3. **Public launch:** outside this spec. Depends on the authority's written answer.
