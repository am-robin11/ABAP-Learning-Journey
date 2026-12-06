# ABAP Learning Journey

![ABAP](https://img.shields.io/badge/language-ABAP-0FAAFF?style=flat-square)
![SAP S/4HANA and SAP BTP ABAP environment](https://img.shields.io/badge/SAP-S%2F4HANA%20%7C%20BTP%20ABAP%20Environment-0A6ED1?style=flat-square)

I built these exercises, assignments, and projects during the SAP track of my ERP developer training. They follow my progress from a first `WRITE` report through interactive ALV reporting, Smart Forms, ABAP CDS, and a draft-enabled RAP business object.

[Repository map](#repository-map) · [Featured projects](#featured-projects) · [Run the examples](#run-the-examples) · [Roadmap](#roadmap)

## Repository map

| Folder | What you'll find |
| --- | --- |
| [01 · Fundamentals](01-fundamentals/) | Data types, loops, internal tables, Open SQL, `FORM` routines, and selection screens. |
| [02 · ALV reports](02-alv-reports/) | Classic flight and route grids using `REUSE_ALV_GRID_DISPLAY`, field catalogs, selection filters, and available-seat calculations. |
| [03 · Function modules](03-function-modules/) | Trainee lookup and salary update functions with classic exceptions and a caller report. |
| [04 · Smart Forms](04-smartforms/) | Flight Schedule form export and an ABAP driver that filters flights and opens print preview. The form totals prices separately by currency. |
| [05 · Module pool](05-module-pool/) | Main program and includes from a Dynpro exercise, including an employee lookup routine. |
| [06 · Object-oriented ABAP](06-oop/) | Local and global classes, inheritance, notification interfaces, and a [bank account exercise](06-oop/class-and-interface/). |
| [07 · CDS views](07-cds-views/) | Seven flight-data views covering parameters, joins, `CASE`, aggregation, SQL functions, and associations, plus three [ABAP consumer reports](07-cds-views/se38-consumers/). |
| [08 · RAP Travel Request](08-rap-travel-request/) | Managed business object with draft handling, UI annotations, and an OData V4 UI service definition. |
| [09 · Assignments](09-assignments/) | Employee Salary ALV and Salary Slip, with a report-to-form link in the Day 2 bonus. |

## Featured projects

### Employee Salary ALV and Salary Slip

| Source | What to look for |
| --- | --- |
| [Employee Salary ALV · Day 2 bonus](09-assignments/assignment-01-employee-salary-alv/zr30278_emp_pay_v3_day2_bonus.abap) | Object-oriented ALV via `CL_SALV_TABLE`, employee and period filters, status icons, and payroll summaries by department and currency. Select an employee ID for details or a salary month to preview that month's slip. |
| [Salary Slip driver](09-assignments/assignment-02-salary-slip/zr30278_sal_slip.abap) | Reads an employee's payroll record for the selected year and month, calculates gross pay, deductions, and net pay, and passes the results to the Smart Form. It also offers a data verification view. |

The ALV folder has three revisions of the same SAP report, `ZR30278_EMP_PAY`. Use the Day 2 version to follow the handoff to `ZR30278_SAL_SLIP`.

### Travel Request

This managed business object uses the ABAP RESTful Application Programming Model (RAP) to support create, update, and delete with draft handling. A determination sets the initial status and currency, a save validation checks the required fields and estimated cost, and the **Approve** action changes the status from New to Approved.

| Layer | Source |
| --- | --- |
| Data model | [Root CDS view entity](08-rap-travel-request/zr_travel_req_am.asddls) |
| Behavior | [Managed behavior definition](08-rap-travel-request/zr_travel_req_am.asbdef) and [local handler implementation](08-rap-travel-request/zbp_r_travel_req_am_local_types.abap) |
| Projection | [Projection view](08-rap-travel-request/zc_travel_req_am.asddls) and [projection behavior](08-rap-travel-request/zc_travel_req_am.asbdef) |
| UI and service | [Metadata extension](08-rap-travel-request/zc_travel_req_am.asddlxs) and [OData V4 UI service definition](08-rap-travel-request/zui_travel_req_am_o4.asrvd) |

## Run the examples

I used SAP GUI on an SAP S/4HANA training system for the classic exercises, Eclipse with ABAP Development Tools (ADT) for CDS and RAP, and an SAP BTP ABAP environment trial for Travel Request.

### Run your first report

1. In SAP GUI, open `SE38` and create an executable report named `ZAM_HELLO`.
2. Paste the [first `WRITE` report](01-fundamentals/01_hello_world.abap) and activate it.
3. Press **F8** to run it. The report uses local variables and requires no custom dictionary objects.

### Set up the SAP objects

The repository contains individual source exports. For larger examples, create the corresponding repository objects in SAP and activate their dependencies first. Use the object name declared in the source because filenames sometimes include a lesson number or revision suffix. Many practice objects use the `ZAM_*` prefix, and the payroll objects include `30278` in their names.

| Example | What to set up |
| --- | --- |
| Flight ALV and CDS | Use the SAP flight demo tables and sample data (`SFLIGHT`, `SPFLI`, `SCARR`) where referenced. The route ALV also uses the `ZAM_FLIGHT_ROUTE` DDIC structure. Activate the CDS data definitions in ADT before running their consumer reports. |
| Trainee exercises | Recreate or adapt `ZTRAINEE1`. For the function module exercise, create the interfaces and exceptions in `SE37` using the caller report as a reference. Use training records for examples that modify the table. |
| Flight Schedule Smart Form | Create the `ZTT_AM_SFLIGHT` table type and check the form's style references. Upload the [Flight Schedule XML](04-smartforms/zam_sf_flightschedule.xml) in `SMARTFORMS`, activate the form, and run the [driver](04-smartforms/zam_smartforms_demo.abap) in `SE38`. |
| Employee module pool | Set up `ZEMPLOYEE`, the Dynpro screen and flow logic, and its PBO and PAI includes. Match the include names in the main program to the objects you create. |
| Payroll assignments | Set up the payroll DDIC objects, including `ZT30278_EMP`, `ZT30278_SALARY`, and search help `ZH30278_EMP`. To preview the slip, create and activate `ZSF30278_SAL_SLIP` with the interface expected by the driver. |
| Travel Request | Set up the active and draft tables (`ZTRAVEL_REQ_AM` and `ZTRAVEL_REQ_AM_D`), behavior pool, and access controls. Check that the `I_CurrencyStdVH` value help is available. In ADT, create an **OData V4 – UI** service binding for the service definition. |

## Roadmap

- [ ] Organise the source as an [abapGit](https://abapgit.org) repository.
- [ ] Add more RAP exercises with determinations, validations, and actions.
- [ ] Add ABAP Unit tests.
- [ ] Practise exception classes and class-based error handling.
- [ ] Build an end-to-end ABAP project with a complete business workflow.

## Author

**Ajher** · Dhaka, Bangladesh · SAP ABAP and Salesforce learner

Feedback and suggestions are welcome through GitHub Issues.
