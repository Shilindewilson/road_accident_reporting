Road Accident Reporting App

A mobile application built with Flutter and Firebase designed to enable users to quickly report road accidents, share real-time GPS locations, and view incident maps.

Key Features

* User Authentication: Secure user registration and login powered by Firebase Authentication.
* Interactive Map Integration: Real-time map display using Flutter Map to pinpoint accident scenes.
* Live Location Tracking: Automatic GPS coordinate detection via Geolocator.
* Accident Reporting Form: Structured form to submit accident details, severity, and location data.

Tech Stack

* Frontend: Flutter (Dart)
* Backend & Auth: Firebase Core & Firebase Authentication
* Maps & Location: Flutter Map, LatLong2, Geolocator
* Local Storage: Shared Preferences

Group Members & Contributions


Member Name	GitHub Username	Assigned Role / Contribution
Shilinde Wilson
	@Shilindewilson	Project Architecture, Firebase Setup, Map Integration & Core Reporting Form
[Jina la Member 2]
	@username2	UI/UX Improvements & Form Validation
[Jina la Member 3]
	@username3	Testing, Debugging & Documentation
[Jina la Member 4]
	@username4	Additional Screens & Styling



How to Run Locally

1. Clone this repository:bash
git clone https://github.com/Shilindewilson/road_accident_reporting.git

2. Navigate to the project directory:bash
cd road_accident_reporting

3. Install dependencies:bash
flutter pub get

4. Add your google-services.json file inside android/app/.
5. Run the application:bash
flutter run
