<div align="center">

# ABAP Learning Journey

**Code, experiments and projects from my SAP ABAP development training: from first `WRITE` statement to ALV reports, OOP, CDS views and RAP.**

![Language](https://img.shields.io/badge/language-ABAP-0FAAFF?style=flat-square)
![Platform](https://img.shields.io/badge/SAP-S%2F4HANA%20%7C%20BTP%20ABAP%20Environment-0A6ED1?style=flat-square)
![Status](https://img.shields.io/badge/status-actively%20growing-2ea44f?style=flat-square)

</div>

---

## About

This repository is my living portfolio of ABAP work. It started during the ERP / SAP track of my software developer training and will keep growing as I learn more: new topics, assignments and personal projects are added over time.

Everything here is written by me while learning, so expect a mix of **classroom practice programs**, **assignments** and **small reference implementations**. Code is organised by topic, roughly in the order I learned it.

## Table of contents

- [Repository structure](#repository-structure)
- [What's inside](#whats-inside)
- [Environment](#environment)
- [Naming conventions](#naming-conventions)
- [How to use the code](#how-to-use-the-code)
- [Roadmap](#roadmap)
- [Author](#author)

## Repository structure

```text
abap-learning-journey/
├── 01-fundamentals/          Data types, operators, loops, internal tables, FORMs, selection screens
├── 02-alv-reports/           Classic ALV (REUSE_ALV) reports on flight data
├── 03-function-modules/      Function modules with exceptions
├── 04-smartforms/            Smartform export (flight schedule) and driver program
├── 05-module-pool/           Dialog programming: Employee CRUD screen (PBO/PAI)
├── 06-oop/                   Classes, inheritance, interfaces, bank account class
├── 07-cds-views/             CDS views: parameters, joins, CASE, aggregation, functions, associations
├── 08-rap-travel-request/    RAP managed app with draft: Travel Request (OData V4 UI)
└── 09-assignments/           Graded assignments (employee salary ALV, salary slip)
```

## What's inside

### 01 · Fundamentals
| File | Topic |
|---|---|
| `01_hello_world.abap` | First report, `WRITE`, variables, comments |
| `02_demo.abap` | Basic statements practice |
| `03_data_types.abap` | Elementary data types and declarations |
| `04_operators.abap` | Arithmetic, comparison and logical operators |
| `05_loops.abap` | `DO`, `WHILE`, `LOOP AT` |
| `06_student_results.abap` | Custom structured types and internal tables |
| `07_trainee_internal_tables.abap` | Work areas, internal tables and Open SQL on a custom table |
| `08_day3_table_operations.abap` | `READ TABLE`, table processing |
| `09_modularization_forms.abap` | Subroutines (`FORM` / `PERFORM`) with `USING` and `CHANGING` |
| `10_selection_screen_parameters.abap` | `PARAMETERS` and user input |
| `11_select_options.abap` | `SELECT-OPTIONS` ranges |

### 02 · ALV reports
- `zam_alv_report.abap`: ALV grid with field catalog and layout on `SFLIGHT`.
- `zam_flight_route.abap`: flight and route report with selection screen filters (`SFLIGHT` + `SPFLI`).

### 03 · Function modules
- `z_get_trainee.abap`: reads a trainee by ID, raises `not_found`.
- `z_update_trainee_salary.abap`: validates and updates salary, raises `invalid_salary` / `not_found`.
- `zam_fm_practice.abap`: test report that calls the function modules.

### 04 · Smartforms
- `zam_sf_flightschedule.xml`: exported Smartform *Flight Schedule*.
- `zam_smartforms_demo.abap`: driver program that calls the form.

### 05 · Module pool (dialog programming)
Employee management screen built from a main program plus `TOP` and `F01` includes: display, and the CRUD operations via function codes and Open SQL.

### 06 · Object-oriented ABAP
- Local classes, **inheritance** (`Engine` → `Bus`) and **interfaces** (`notification` implemented by SMS and push classes).
- Global class `ZCL_BANKACCOUNT` (SE24) with constructor, `deposit_cash`, `check_balance`, `check_account`, plus `ZIF_TEST1` interface and test programs.

### 07 · CDS views
Progressive series on the flight data model: basic view with parameters → join → `CASE` → aggregation → SQL functions → associations, each consumed from a classic report in `se38-consumers/`.

### 08 · RAP: Travel Request app
A managed RAP business object with draft handling:

| Artifact | File |
|---|---|
| Root CDS view entity | `zr_travel_req_am.asddls` |
| Behavior definition | `zr_travel_req_am.asbdef` |
| Behavior implementation (local types) | `zbp_r_travel_req_am_local_types.abap` |
| Projection view + behavior | `zc_travel_req_am.asddls` / `.asbdef` |
| Metadata extension (UI annotations) | `zc_travel_req_am.asddlxs` |
| Service definition (OData V4 UI) | `zui_travel_req_am_o4.asrvd` |

### 09 · Assignments
- **Assignment 01, Employee Salary ALV:** report over two custom tables (employee and salary) with selection screen, in three iterations from the legacy version to the one with the Day 2 bonus.
- **Assignment 02, Salary Slip:** salary slip report driven by employee, year and month.

## Environment

| Area | Used |
|---|---|
| ABAP development | SAP GUI (SE38, SE80, SE11, SE24, SE37, SMARTFORMS) and ABAP Development Tools (Eclipse) |
| Backend | SAP S/4HANA training system |
| Cloud / RAP | SAP BTP ABAP Environment (trial) |

## Naming conventions

- All custom objects start with `Z`.
- `ZAM_*` marks my own objects in the shared training system, to avoid clashes with other trainees.
- Files are named after the repository object they came from, lower-cased, with an extension that matches the object type:

| Extension | Object |
|---|---|
| `.abap` | Reports, classes, function modules, includes |
| `.asddls` | CDS view / view entity (DDL source) |
| `.asbdef` | Behavior definition |
| `.asddlxs` | Metadata extension |
| `.asrvd` | Service definition |
| `.xml` | Smartform export |

## How to use the code

These files are plain-text exports, so they are meant to be read and copied rather than imported as a package:

1. Open the file and copy its contents.
2. In SAP GUI, create the object with the matching transaction (for example `SE38` for a report, `SE24` for a class) with the same Z-name, or in ADT create the matching source object.
3. Paste, activate, run.

Many programs depend on **custom dictionary objects** (tables, data elements, search helps such as `ZTRAINEE1`, `ZEMPLOYEE`, `ZT30278_EMP`) that are not included here. Create these first or adjust the code to your own tables.

> The Smartform XML can be uploaded in `SMARTFORMS` via *Utilities → Upload Form*.

## Roadmap

- [ ] Convert exports to an [abapGit](https://abapgit.org) compatible structure
- [ ] More RAP: validations, determinations, actions
- [ ] Unit tests with ABAP Unit
- [ ] Exception classes and class-based error handling
- [ ] Personal end-to-end ABAP project

## Author

**Ajher**: Dhaka, Bangladesh · learning SAP ABAP and Salesforce.

Feedback and suggestions are welcome: open an issue or reach out on GitHub.
