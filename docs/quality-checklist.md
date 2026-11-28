# Application quality checklist

Use this checklist when building or reviewing a portfolio project.

## Product and UX
- [ ] The target user and primary problem are clear.
- [ ] The main user journey works from start to finish.
- [ ] Empty, loading, success and error states are designed.
- [ ] Layouts work on mobile, tablet and desktop.
- [ ] Forms have labels, validation and useful feedback.
- [ ] Keyboard navigation and visible focus are supported.

## Engineering
- [ ] Code is organized into understandable modules.
- [ ] Inputs are validated at the application boundary.
- [ ] Errors are handled without exposing secrets.
- [ ] API keys and credentials are kept out of source control.
- [ ] Data persistence and its limitations are documented.
- [ ] Tests cover important success and failure paths.

## Delivery
- [ ] README explains prerequisites, setup and run commands.
- [ ] Screenshots show the actual application.
- [ ] Known limitations and demo data are disclosed.
- [ ] A reviewer can reproduce the project locally.
- [ ] Deployment instructions are included only when verified.

## Before calling something production-ready
Add appropriate authentication, authorization, observability, backups, migrations, rate limits, privacy controls, security review, accessibility checks and deployment monitoring. A working demo is not automatically a production service.
