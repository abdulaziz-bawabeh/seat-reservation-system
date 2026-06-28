\# Seat Reservation System



Seat Reservation System is a simple event seat reservation application built with \*\*Laravel\*\* for the backend and \*\*Flutter\*\* for the frontend.



The project allows users to browse available events, choose seats, and make reservations. It also includes an admin side where the responsible employee can manage events and monitor system operations.



\## Project Idea



The main idea of this system is to make the process of booking seats for conferences, events, and ceremonies easier and more organized.



Instead of managing reservations manually, the system provides a digital platform where:



\* Users can view available events.

\* Users can select the number of seats they want.

\* Users can choose their preferred seats.

\* Admins can add, edit, or delete events.

\* Admins can monitor user reservations and system activities.



\## Main Features



\### User Features



\* Register and log in

\* Browse available events

\* View event details

\* Select seats

\* Book seats for events

\* View personal bookings

\* Cancel reservations

\* Track reservation history



\### Admin Features



\* Add new events

\* Edit event information

\* Delete or cancel events

\* Manage event seats

\* View event participants

\* Monitor booking operations

\* Monitor login and system activity logs



\## Technologies Used



\### Backend



\* Laravel

\* PHP

\* MySQL

\* RESTful APIs



\### Frontend



\* Flutter

\* Dart



\## Project Structure



```text

seat-reservation-system/

├── Backend/     # Laravel backend

├── Flutter/     # Flutter frontend

└── .gitignore

```



\## Backend Setup



Go to the backend folder:



```bash

cd Backend

```



Install Laravel dependencies:



```bash

composer install

```



Create the environment file:



```bash

copy .env.example .env

```



Generate the application key:



```bash

php artisan key:generate

```



Configure the database in the `.env` file:



```env

DB\_DATABASE=seat\_reservation\_system

DB\_USERNAME=root

DB\_PASSWORD=

```



Run database migrations:



```bash

php artisan migrate

```



Run seeders if needed:



```bash

php artisan db:seed

```



Start the Laravel server:



```bash

php artisan serve

```



\## Flutter Setup



Go to the Flutter folder:



```bash

cd Flutter

```



Install Flutter dependencies:



```bash

flutter pub get

```



Run the application:



```bash

flutter run

```



\## Notes



\* The `.env` file is not included in this repository for security reasons.

\* Use `.env.example` to create your local `.env` file.

\* The `vendor`, `build`, `.dart\_tool`, and other generated folders are ignored using `.gitignore`.

\* This project is developed as a full-stack application using Laravel and Flutter.



\## Project Status



The project is developed as an academic/practical full-stack system for managing event and conference seat reservations.



