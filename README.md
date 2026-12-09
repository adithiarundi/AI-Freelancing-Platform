# AI-Freelancing-Platform
AI Projects and Services Freelancing Platform – Group 60 Coursework

![Landing page] (docs/landing-page.png)

A PHP, MS SQL server web application where clients find AI talent and freelancers turn complex challenges into real projects. It covers the full workflow from registration to projects, proposals, assignments, progress tracking, payments, reviews, complaints and reports. 

## Contributors and the Team
| Member 01 | Teesha Udari | <br>
| Member 02 | Adithi Arundi | <br>
| Member 03 | Mewni Kulathunga | <br>
| Member 04 | Chavini Dinisha | <br>

## Features
- **Roles:** Client, Freelancer, Admin and Manager, each with their own dashboard and role-based access control
- **Authentication:** registration, sign in/out, hashed passwords, CSRF protection
- **Clients:** post projects, review proposals, accept or reject them, record payments, review freelancers, raise complaints
- **Freelancers:** manage profile, skills and services, submit proposals, track assignments, post progress updates
- **Admin/Manager:** manage users, skills, services and complaints, view revenue and performance reports

## REQUIRED!
**Before running the app, change the server name in 'config/database.php' to your own SQL server instance.**

## Sample accounts
All sample users share the password 'Welcome@123'.

| Client | nimal@lankaretail.com | <br>
| Freelancer | kasun.f@gmail.com | <br>
| Admin | tharushi.s@gmail.com | <br>
| Manager | m.chen@fidz.sg | <br>

## Project structure
**config/**          SQL Server connection <br>
**database/**        SQL scripts (01-08) + the full database <br>
**includes/**        auth, session, CSRF, query and HTML helpers <br>
**interfaces/**      role dashboards (admin, manager, client, freelancer) <br>
**modules/**         projects, proposals, assignments, payments, review, complaints, reports, profile_services, profile_skills, profile, project_view, etc <br>
**public/**          landing, register, login, logout, CSS, JS
