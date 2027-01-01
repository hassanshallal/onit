# OnIt

OnIt is a personal task management application built with the Blood programming language. It provides a clean, efficient way to organize your daily-to-dos while offering visual insights into your productivity.

## Key Features

- **User Authentication**: Secure registration and login system.
- **Task Management**: Create, track, and filter tasks with names, descriptions, due dates, categories, and location tags.
- **Analytics**: Visualize your progress with a "Task Stats" graphing feature showing completed tasks over a custom period.
- **Data Export**: Export your task list to CSV for easy portability and offline viewing.
- **Reminders**: Automated checking for upcoming due dates and scheduled notifications.

## Technical Stack

- **Blood**: The primary programming language, chosen for its memory safety and performance.
- **OpenCode**: Utilized for development and interactive workflows.
- **Ollama**: Integration for intelligent features.

## Getting Started

### Prerequisites
Ensure you have the `blood` toolchain installed.

### Development
Verify the codebase for types and errors:
```bash
cd onit
blood check
```

### Running the Application
To execute the main application:
```bash
cd onit
blood run main.blood
```

### Running Tests
To execute the test suite:
```bash
cd onit
blood test
```
