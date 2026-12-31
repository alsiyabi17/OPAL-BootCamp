# OPAL BootCamp

My work from the OPAL BootCamp: Java console programs, database design, and SQL Server practice.

## What's inside

| Folder | Contents |
|---|---|
| [`Tasks/`](Tasks) | Java exercises and small console apps |
| [`DBTasks/`](DBTasks) | ER diagrams, table mapping and normalisation |
| [`SqlPractice/`](SqlPractice) | SQL tasks on three databases, from creating tables to aggregation |

## Tech stack

- Java 17 (Amazon Corretto), with no external libraries
- SQL Server 2022 (T-SQL)
- IntelliJ IDEA

## Java

| Program | What it does |
|---|---|
| [`StarTask`](Tasks/StarTask.java) | Prints a diamond of stars |
| [`ToolboxApp`](Tasks/ToolboxApp/src/ToolboxApp/ToolboxApp.java) | Menu with nine small tools, such as temperature conversion, factorial and prime check |
| [`ArraysTask`](Tasks/ToolboxApp/src/ArraysTask/ArraysTask.java) | Array practice: sum, average, largest, smallest, search, reverse and grades |
| [`JavaPatternPapers`](Tasks/ToolboxApp/src/JavaPatternPapers/JavaPatternPapers.java) | Ten patterns made with nested loops |
| [`ATMProject`](Tasks/ToolboxApp/src/ATMProject/ATMProject.java) | ATM simulation with PIN login, deposits, withdrawals, transfers and a receipt |
| [`TryCatch`](Tasks/ToolboxApp/src/TryCatch/TryCatch.java) | Writes, reads and copies a text file, with exception handling |
| [`CustomerFeedbackPortal`](Tasks/ToolboxApp/src/CustomerFeedbackPortal/CustomerFeedbackPortal.java) | Adds, searches and deletes customer feedback, and saves it to a file |

### Run a program

With JDK 17 installed, run any file from the root of the repository:

```bash
git clone https://github.com/alsiyabi17/OPAL-BootCamp.git
cd OPAL-BootCamp
java Tasks/ToolboxApp/src/ToolboxApp/ToolboxApp.java
```

`TryCatch` and `CustomerFeedbackPortal` save their text files in the folder you run them from.

## Database design

| File | Contents |
|---|---|
| [Company ER diagram](DBTasks/IMG_1059.jpeg) | Hand-drawn diagram of employees, departments, projects and dependents |
| [Help Desk ER diagram](DBTasks/HelpDeskTask.png) | Entities and relationships of the help desk system |
| [Help Desk mapping](DBTasks/HelpDeskMapping.drawio.png) | The diagram mapped to tables and foreign keys |
| [Help Desk normalisation](<DBTasks/Help Desk Normalisation 1.pdf>) | 1NF, 2NF and 3NF, step by step |
| [DocVault ER diagram](<DBTasks/DocVault ERD.drawio.png>) | Entities and relationships of a document management system |

## SQL practice

Each database has 10 tables and the same five topics.

| Topic | Help Desk | Document Management | Support Ticket |
|---|---|---|---|
| Create tables, constraints and tests | [DDL](SqlPractice/HelpDeskDDL) | [DDL](SqlPractice/DocumentManagementDDL) | [DDL](SqlPractice/SupportTicketDDL) |
| Insert, update, delete and transactions | [DML](SqlPractice/HelpDeskDML) | [DML](SqlPractice/DocumentManagementDML) | [DML](SqlPractice/SupportTicketDML) |
| Select, filter and sort | [DQL](SqlPractice/HelpDeskDQL) | [DQL](SqlPractice/DocumentManagementDQL) | [DQL](SqlPractice/SupportTicketDQL) |
| Joins | [Joins](SqlPractice/HelpDeskJoins) | [Joins](SqlPractice/DocumentManagementJoins) | [Joins](SqlPractice/SupportTicketJoins) |
| Aggregation and grouping | [Aggregation](SqlPractice/HelpDeskAggregation) | [Aggregation](SqlPractice/DocumentManagementAggregation) | [Aggregation](SqlPractice/SupportTicketAggregation) |

### Files in each folder

- `Task.sql`: the solution
- `Sample_Data.sql`: the data for the queries (DQL and Joins)
- `Tests.sql` and `Test_Results.txt`: checks that the constraints work (DDL)
- `Design_Note.md`: the reasons for my choices (most folders)
- `Screenshots/`: the query results (DQL, Joins and Aggregation)

### Run the scripts

> **Warning:** the DDL scripts drop and recreate the tables. The DML and `Sample_Data.sql` scripts delete all rows before they add new ones. Use a practice server.

1. For Help Desk only, create the database first with `CREATE DATABASE help_desk;`. The other two DDL scripts create their own.
2. Run `Task.sql` in the DDL folder to create the tables.
3. Run `Task.sql` in the DML folder.
4. For DQL and Joins, run `Sample_Data.sql` and then `Task.sql` in the same folder.
5. For Aggregation, load `Sample_Data.sql` from the matching Joins folder, and then run `Task.sql`.

If you run the Document Management DDL script again, SQL Server reports that the database already exists. The script then continues and recreates the tables.

## Author

Mohammed Alsiyabi ([@alsiyabi17](https://github.com/alsiyabi17))
