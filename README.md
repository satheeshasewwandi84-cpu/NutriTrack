NutriTrack – Smart Nutrition Manager

A Flutter-based mobile application designed to help users manage their daily nutrition and maintain healthy eating habits.

Project Overview

NutriTrack is a smart nutrition management application that allows users to record meals, monitor nutritional intake, manage nutrition goals, and view their meal history.

The application uses Firebase for backend services and Provider for state management.

Main Features

- User Authentication:User registration and login using Firebase Authentication.
- Dashboard:View daily nutritional summaries.
- Add Meal:Record meals with calories, protein, carbohydrates, and fat.
- Meal History:View previously recorded meals.
- Edit and Delete Meals:Update or remove meal records.
- Search Meals:Find meal records easily.
- Nutrition Goals:Set and manage personal nutrition targets.
- Nutrition Tips:Read useful tips about healthy eating.
- Profile Management:View and manage user profile information.
- Offline Support:Firestore offline persistence helps the application access cached data when the device is offline.

Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| Provider | State management |
| Android Studio | Development environment |
| Git and GitHub | Version control |

Application Design

NutriTrack uses a modern and minimal Green and White colour theme.

- Primary Colour: `#2E7D32`
- Secondary Colour: `#81C784`
- Background Colour: `#F1F8E9`
- White: `#FFFFFF`

The application uses bottom navigation to provide easy access to its main sections.

Application Screens

1. Welcome / Login Screen
2. Registration Screen
3. Dashboard Screen
4. Add Meal Screen
5. Meal History Screen
6. Nutrition Goals Screen
7. Nutrition Tips Screen
8. Profile Screen

Backend Integration

Firebase services are used to support the application's backend functionality.

- Firebase Authentication manages user registration and login.
- Cloud Firestore stores application data.
- Firestore offline persistence supports access to cached data without an internet connection.

State Management

The Provider package is used to manage application state and update the user interface when data changes.

Installation and Setup

1. Clone the repository:

   git clone https://github.com/satheeshasewwandi84-cpu/NutriTrack.git 

2. Open the project in Android Studio or Visual Studio Code.

3. Install the required dependencies:

   `flutter pub get`

4. Configure Firebase for the project using the appropriate Firebase configuration files.

5. Run the application:

   `flutter run`

Project Structure

NutriTrack/
├── android/
├── assets/
│   └── images/
├── lib/
├── test/
├── pubspec.yaml
└── README.md

Future Improvements

- Further improvements to nutrition tracking and reporting.
- Additional testing and user experience improvements.

Author

NutriTrack Development Project

Developed as part of the CI6330 coursework.

## License

This project was developed for academic purposes.
