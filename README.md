# Rapid Desk

Rapid Desk is a complete service desk and ticket management system designed to help organizations manage support requests, employees, departments, categories, reviews, and ticket workflows from a centralized platform.

The project consists of a Flutter mobile application, Node.js/Express backend, and web frontend.

---

## Project Structure

Rapid-Desk/
│
├── rapid_desk_app/          # Flutter Mobile Application
│
├── rapid_desk_backend/      # Node.js + Express Backend API
│
├── rapid_desk_frontend/     # Web Frontend
│
└── README.md

Rapid Desk App

The mobile application is built using Flutter and provides role-based access for different users.

Features
User Login
User Signup
Email OTP Verification
Forgot Password
Password Reset
Ticket Creation
Ticket Management
Ticket History
Ticket Reviews
Categories and Subcategories
QR Code Scanner
Notifications
User Profile
Settings
Theme Support
HOD Dashboard
HOD Worker Management
HOD Ticket Management
HOD Reviews
Admin Dashboard
Media Upload and Preview
Technologies
Flutter
Dart
Firebase
REST APIs
Android
iOS
Web
Windows
macOS
Linux
Backend

The backend provides REST APIs for authentication, users, tickets, categories, administration, notifications, and other application services.

Technologies
Node.js
Express.js
MySQL
Firebase
JWT Authentication
Nodemailer
Multer
REST API
Backend Structure
rapid_desk_backend/
│
├── config/
├── controllers/
├── middlewares/
├── routes/
├── utils/
├── assets/
├── uploads/
│
├── app.js
├── server.js
├── package.json
└── package-lock.json
API Modules
Authentication
Admin
Super Admin
HOD
Categories
Tickets
Notifications
File Uploads
Email and OTP Services
Frontend

The Rapid Desk frontend provides the web-based interface for managing and interacting with the service desk system.

Features
Authentication
Dashboard
Ticket Management
Category Management
User Management
HOD Management
Admin Management
Reviews
Settings
Profile Management
Responsive Interface
Installation
Clone the Repository
git clone https://github.com/toshak10243/Rapid-Desk.git
cd Rapid-Desk
Flutter App Setup

Navigate to the Flutter application:

cd rapid_desk_app

Install dependencies:

flutter pub get

Run the application:

flutter run
Backend Setup

Navigate to the backend:

cd rapid_desk_backend

Install dependencies:

npm install

Start the development server:

npm run dev

Or:

node server.js

Configure the required environment variables before starting the backend.

Frontend Setup

Navigate to the frontend:

cd rapid_desk_frontend

Install dependencies:

npm install

Start the development server:

npm start
Environment Configuration

The backend requires environment-specific configuration such as:

Database credentials
JWT secret
Firebase configuration
Email configuration
API configuration

Create a .env file inside the backend directory and configure the required variables.

Database

Rapid Desk uses MySQL for persistent application data.

The backend database configuration is located in:

rapid_desk_backend/config/db.js

Make sure MySQL is running and the required database is configured before starting the backend.

Authentication

Rapid Desk supports authentication and authorization mechanisms including:

Login
Signup
Email OTP Verification
Forgot Password
Password Reset
JWT-based Authentication
Role-based Access Control
User Roles
Admin
Manage users
Manage categories
Manage tickets
Monitor system activity
Manage service desk operations
HOD
Manage workers
View assigned tickets
Review tickets
Monitor department activity
Employee / User
Create tickets
Track tickets
View ticket history
Submit reviews
Manage profile and settings
Ticket Management

Users can create and manage support tickets with relevant information and media attachments.

The system supports:

Ticket creation
Ticket categorization
Ticket assignment
Ticket status tracking
Ticket history
Image attachments
Video attachments
Audio attachments
Ticket reviews
Notifications

Rapid Desk integrates notification services to keep users updated about important ticket and system activities.

UI and User Experience

The application focuses on:

Clean interface
Responsive layouts
Role-based dashboards
Easy navigation
Consistent design
Mobile-first usability
Development Requirements
Flutter SDK
Dart SDK
Node.js
npm
MySQL
Git
Android Studio or VS Code
Repository Components
Component	Technology	Purpose
Mobile App	Flutter / Dart	Mobile application
Backend	Node.js / Express	REST API and business logic
Database	MySQL	Application data
Frontend	Web Technologies	Web application
Authentication	JWT / Firebase	Authentication and authorization
Project Status

Rapid Desk is currently under active development.

New features, improvements, bug fixes, and optimizations may be added as development continues.

Development

Developed and maintained by Toshak Sharma.

License

This project is proprietary software.

Unauthorized copying, distribution, modification, or commercial use is not permitted without prior permission from the project owner.



Isko root ke `README.md` me rakhna:


```text
Rapid desk/
├── README.md
├── rapid_desk_app/
├── rapid_desk_backend/
└── rapid_desk_frontend/

Phir:

git add README.md
git commit -m "Add project documentation"
git push
