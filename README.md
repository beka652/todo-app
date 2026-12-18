# Flutter Todo App

A simple two-screen todo list app built with Flutter.

## Features

- Add, edit and delete todos
- Mark todos as done (shown with a strikethrough)
- Optional note and due date (via the date picker)
- Undo a delete from the snackbar
- Empty state with an "Add your first todo" button

## Screens and routes

| Route         | Screen                                   |
| ------------- | ---------------------------------------- |
| `/`           | Todo list                                |
| `/todo/new`   | Todo detail (new todo)                   |
| `/todo/:id`   | Todo detail (edit/delete existing todo)  |

An unknown todo id shows "Todo not found".

## Getting started

1. Make sure [Flutter](https://docs.flutter.dev/get-started/install) is installed.
2. Add the Material package:
   ```bash
   flutter pub add material_ui
   ```
3. Put `main.dart` in the `lib/` folder.
4. Run the app:
   ```bash
   flutter run
   ```

## Notes

- Todos are stored in memory only, so they reset when the app restarts.
- The whole app lives in a single file, `lib/main.dart`.

## AI usage

AI (Claude) was used to assist with writing the code and to help me understand the different UI widgets that Flutter provides.