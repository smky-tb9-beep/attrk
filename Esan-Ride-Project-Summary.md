# Esan Ride: Project Summary

**City:** Attock, Punjab, Pakistan
**Date:** 28 December 2026
**Stage:** Planning. No code has been written yet.
**Name:** "Esan Ride" is a working name taken from the project folder.

This is an organised summary of our discussion, not a word-for-word transcript.

---

## 1. The idea

An app for one city that connects two groups:

- **Customers** who need a rickshaw
- **Service providers:** rickshaw, loader rickshaw and home-shifting drivers

Many drivers wait at chowks or their own regular stops, and customers normally reach them by phone. The app shows which drivers are nearby and lets the customer call them directly.

Drivers are not always online, so each one also saves a permanent stop where he can usually be found.

**In one line:** a live phone directory with a map, not a full ride-booking app.

### Services

| Service | Used for | Extra details on the listing | How customers use it |
|---|---|---|---|
| **Rickshaw** | Carrying passengers | Number of seats | Needs one now, so nearest and live drivers come first |
| **Loader rickshaw** | Shop stock, furniture, appliances, building material | Load capacity, open or covered body, helper available | Often same day, so distance and capacity both matter |
| **Home shifting** | Moving a whole house or office | Vehicle type (pickup, Shehzore, truck), size, number of helpers, packing offered, areas covered | Usually planned ahead, so vehicle size, photos and ratings matter more than distance |

Every listing also has the driver's name, photo, phone number, vehicle photo, number plate, stop or base, and timings. A driver can offer more than one service.

**Can be added later without rebuilding the app:** water tanker, tractor trolley, crane or recovery vehicle, school pick and drop, and car rental. These are suggestions, not decisions.

---

## 2. Where decisions stand

### Decided by you

- Launch city is Attock
- Services are rickshaw, loader rickshaw and home shifting, with room for more
- Customers call drivers directly
- Drivers can save a permanent stop
- Build and run the app privately first; publish on the Play Store only after the legal side is confirmed
- Driver photo, vehicle photo, CNIC and licence will be stored in future
- Running costs must stay very low

### Recommended, waiting for your yes

- Supabase (PostgreSQL) on the free plan
- Flutter for the mobile app, Android first
- One app for both customers and drivers
- Customers browse without login and give a phone number at the first call
- The business model in section 8

### Still open

- Who will write and maintain the code
- App language (suggested: Urdu first, plus English)
- Final app name and legal business name
- Whether a Punjab ride-hailing licence is needed

---

## 3. How the app will work

### Customer

1. Opens the app and picks a service: **Rickshaw**, **Loader rickshaw** or **Home shifting**.
2. Lets the app find his location, or picks a chowk.
3. Sees matching drivers:
   - **Live now:** the driver is online and sharing his location
   - **Usually at this stop:** he is offline, so his saved stop and timings are shown
4. For loader or home shifting, can filter by load size, vehicle type and helpers.
5. Taps **Call**, and the phone dialer opens. The app logs the tap.
6. Is asked later, "Did you get the ride?" (or "Did the job get done?" for loader and shifting). He can rate or report the driver.

The last driver list is saved on the phone, so he can still call when his internet is down.

### Driver

1. Is registered in person: service type, photo, number, plate, stop, timings, the extra details for his service, and signed consent.
2. Switches between **Available** and **Busy**.
3. Shares his location only while Available, and mainly when he has moved.
4. Drops back to "Usually at this stop" if updates stop for about 5 minutes.

A driver with a basic phone can still be listed using only his stop and timings.

### Admin

- Add, approve or hide drivers in each service
- Add or switch off a service
- Manage stops
- Handle complaints

### Left out of version one

Booking, in-app payment and fare setting. These would make it look more like a ride-hailing company.

---

## 4. Main risks

| Risk | How we reduce it |
|---|---|
| Calls go unanswered | Several drivers per stop, "Did you get the ride?", rank drivers who answer higher |
| Offline driver looks available | Clearly separate "Live now" from "Usually at this stop" |
| Drivers don't sign up themselves | Register them in person at each stop |
| A service looks empty at launch | Show a service to customers only when it has enough drivers (suggested: 10 loaders, 5 home shifting) |
| Goods damaged or lost during loading or shifting | Customer and driver agree price, helpers and item list first; policy says who is responsible |
| CNIC or private data leaks | Check documents in person at first; use private storage later |
| Licence turns out to be required | Ask the authority in writing before spending much |

---

## 5. Legal and policy points

*This is general information, not legal advice. A Pakistani lawyer should confirm it.*

- Saying "we are only a platform" helps, but does not remove all responsibility.
- **Customers never receive a driver's CNIC or home address.** They get a complaint number.
- **Police** receive private details only on a verified, written, lawful request, and each request is logged.
- Because rides are arranged by phone, the app can show that Call was tapped, not that a ride happened.
- Staying off the Play Store does not by itself make public use legal.

### Punjab rules to check

- The 2025 Punjab bill requires a licence for app-based ride-hailing companies. It lists a fee of 2 million (presumably rupees) for three years.
- It covers apps that book a vehicle between a set pick-up and drop-off. The text we read does not say whether a call-only directory is covered.
- We read the bill, not the final Act.
- Drivers may also need a route permit and a police character certificate.

**Question for the Punjab Provincial Transport Authority:**

> Does an app that only lists rickshaw, loader rickshaw and home-shifting drivers with a call button need a ride-hailing licence? Do any different rules or permits apply to the goods vehicles?

The bill we read is about vehicles carrying **passengers**. Loader and home-shifting vehicles carry goods, so different rules may apply. We have not checked those yet.

### Policies already drafted

[Esan Ride policies (Attock) - draft](https://claude.ai/artifact/UwHQYDGQswgBGUFB3URKiu) contains the Terms of Use, Driver Agreement with consent, Privacy Policy and complaint steps.

Still to do: fill in the [square brackets], add **vehicle photos** to the consent and privacy sections, extend the wording from rickshaws to **loader and home shifting** (including damaged goods), translate the Driver Agreement into Urdu, and get a lawyer's review.

---

## 6. Technology

| Part | Recommended choice | Reason |
|---|---|---|
| Mobile app | Flutter | One codebase, good Urdu support, iPhone possible later |
| Database | PostgreSQL with PostGIS, on Supabase | Finds nearby drivers easily; the data can be moved later |
| Login and image storage | Supabase | Included in the same service |
| Map | Google Maps SDK | No charge for map loads inside a mobile app |
| Admin panel | Simple website | Easier to manage on a computer |

### Why Supabase

- Nearby search is built into its database add-on.
- Image storage is included in the free plan.
- Firebase's free plan allows 20,000 writes a day. 100 drivers sending a location every minute for 10 hours would use about 60,000.

### Free plan limits

- 500 MB database, 1 GB images, 5 GB downloads a month
- Pauses after one week without activity
- No automatic backups, so we must make our own

A small launch can run on the free plan. The next plan starts at $25 a month, roughly Rs 7,000.

### Built in for the long term

1. Every driver and stop belongs to a **city**.
2. **Service type** is a list: rickshaw, loader rickshaw, home shifting. Each has its own extra details, and one driver can have several.
3. A small layer sits between the app and Supabase, so the host can be changed.
4. Only each driver's latest location is saved.
5. Calls, ratings and complaints have separate tables.

---

## 7. Images and documents

| Item | Who can see it | Storage |
|---|---|---|
| Driver photo, vehicle photo, number plate | Customers | Public |
| CNIC, licence, registration, police certificate | Approved admins only | Private |

For private documents: links that expire, a log of every view, a status (Pending, Approved, Rejected, Expired), expiry reminders, and deletion after the promised period.

| Stage | What is collected |
|---|---|
| Demo | Sample images only |
| Private test | Real driver and vehicle photos; CNIC and licence checked in person, not uploaded |
| Public launch | Document uploads, after security testing and legal approval |

---

## 8. Business model (proposed)

Commission is not practical, because rides are agreed by phone and paid in cash.

| Who | What they get | Price to test |
|---|---|---|
| Customers | Everything | Free |
| Rickshaw drivers | Basic listing | Free |
| Rickshaw drivers (optional) | Labelled "Featured" spot | Rs 300 a month |
| Loader rickshaws | Full listing with load capacity and photos | Rs 1,000 a month, after the free launch period |
| Home shifting | Full listing with vehicle size, helpers and photos | Rs 1,000 a month, after the free launch period |
| Local shops | Ad near their area | Rs 1,500 a month |

### Example month in Attock

These are assumptions, not market data.

| Income | Rs |
|---|---|
| 10 shop ads | 15,000 |
| 15 loader or shifting listings | 15,000 |
| 30 featured rickshaws | 9,000 |
| **Total** | **39,000** |

One city is likely a side income. Growth comes from repeating the model in nearby cities.

**Timing:** free in months 1-3, shop ads and loader listings in months 4-6, Featured spots after that.

**Trust rules:** never hide free drivers, and never sell a "verified" badge.

---

## 9. Launch stages

| Stage | Who uses it | What is in it |
|---|---|---|
| 1. Demo | You, your team, the authority | All three services, with made-up drivers and numbers |
| 2. Private test | About 10 rickshaw, 5 loader and 3 home-shifting drivers with signed consent, and people you know | Real listings, invite only, no fees or ads. Ask the lawyer first |
| 3. Public launch | Everyone in Attock | After the authority's written answer and the lawyer's review |

**Play Store:** the developer account is a one-time $25. A new personal account must first run a test with at least 12 people for 14 days in a row.

---

## 10. Next steps

### You

- [ ] Send the licence question to the Punjab Provincial Transport Authority
- [ ] Find a lawyer to review the policies
- [ ] Ask 10 loader or shifting drivers and 10 shops if they would pay, and ask for a small advance (target: at least 3 of each)
- [ ] Visit 2-3 busy stops and see how many drivers would join
- [ ] Confirm Supabase and the business model
- [ ] Decide who will do the coding

### Claude

- [ ] Add vehicle photos, loader rickshaws and home shifting to the policies
- [ ] Write the database plan, with cities and all three services
- [ ] Plan the customer, driver and admin screens
- [ ] Build a clickable demo with sample Attock stops
- [ ] Write the Urdu Driver Agreement and a short Urdu pitch for loaders and shops

---

## 11. Sources

Prices and rules were checked in December 2026 and can change.

- [Punjab Provincial Motor Vehicles (Amendment) Bill 2025](https://pap.gov.pk/uploads/bills/(24%20of%202025)%20The%20Provincial%20Motor%20Vehicles%20(Amendment)%20Bill%202025.docx)
- [Prevention of Electronic Crimes Act (PECA)](https://www.sja.gos.pk/assets/Updated_Laws/The%20Prevention%20of%20Electronic%20Crimes%20Act%2C%20Rules%20Final%20Index%20(%20Upto%20date%202025).pdf)
- [Police certificates for ride-hailing drivers, TechJuice](https://www.techjuice.pk/ride-hailing-drivers-need-police-certificate-in-punjab/)
- [Supabase pricing](https://supabase.com/pricing)
- [Firebase pricing](https://firebase.google.com/pricing)
- [Google Maps pricing](https://developers.google.com/maps/billing-and-pricing/pricing)
- [Google Play testing rules](https://support.google.com/googleplay/android-developer/answer/14151465)
