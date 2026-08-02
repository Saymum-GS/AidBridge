# AidBridge

## Professional Project Summary
AidBridge is a role-based Flutter application for Bangladesh-focused humanitarian coordination. It presents a clear, organized product identity for incident reporting, shelter guidance, alerts, responder assignments, emergency contacts, and readiness tracking, ensuring seamless field operations during crises.

## Problem the Project Solves
During disaster scenarios, uncoordinated reporting and resource dispatching lead to chaos. AidBridge solves this by providing a robust role-aware platform where citizens can escalate SOS signals while admins and coordinators maintain a clear oversight of shelter capacity, responder availability, and active incidents.

## Main Features
- **Role-aware Dashboards**: Distinct workflows for admin, coordinator, responder, and citizen roles.
- **Incident Reporting & Review**: Full CRUD and review cycle for emergency incidents.
- **Shelter Directory**: Real-time capacity and occupancy tracking.
- **Alert Publishing**: Broadcast-style feed for public emergency alerts.
- **Responder Assignment Flow**: Efficient dispatching of field responders to active incidents.
- **Citizen SOS Escalation**: One-tap emergency escalation for citizens in immediate danger.
- **Emergency Preparedness**: Built-in emergency contacts and readiness checklists.
- **Activity Feed**: Centralized history feed and profile/settings management.

## Technology Stack
- **Framework**: [Flutter](https://flutter.dev)
- **State Management**: [Riverpod](https://riverpod.dev)
- **Routing**: [GoRouter](https://pub.dev/packages/go_router)
- **Backend Services**: [Firebase](https://firebase.google.com)

## Architecture & Approach
AidBridge relies on Firebase for real-time cloud-backed records and project linkage (`aidbridge-51872`), while local preferences preserve onboarding states, theme modes, and session details to ensure rapid access even in low-connectivity environments.

## Installation & Setup Instructions

### Local Setup
Ensure Flutter is installed. Run the following to fetch dependencies:
```powershell
flutter pub get
```

### Running Locally
To launch in the browser during development:
```powershell
flutter run -d edge
```

## Environment-Variable Configuration
Firebase linkage is handled via the CLI. The project connects to:
- **Firebase Project**: `aidbridge-51872`
- **Realtime Database**: `https://aidbridge-51872-default-rtdb.asia-southeast1.firebasedatabase.app`

## Deployment & Available Scripts
The project aligns with standard Firebase deployment patterns for Flutter Web:
```powershell
firebase login
firebase use aidbridge-51872
flutter build web
firebase deploy --only hosting
```
**Expected Hosting URL**: `https://aidbridge-51872.web.app`

## Demo Roles & Accounts
Preview content is functional and Bangladesh-relevant. Names, neighborhoods, and alerts are fictionalized for the AidBridge identity.

| Role | Email | Password |
| --- | --- | --- |
| **Admin** | `bornita@aidbridge.local` | `bridgeadmin` |
| **Coordinator** | `farzana.ops@aidbridge.local` | `coordready` |
| **Responder** | `rifat.field@aidbridge.local` | `fieldready` |
| **Citizen** | `nusrat.citizen@aidbridge.local` | `citizengo` |

## 👨‍💻 Portfolio Information
- **Author**: Md Golam Sharoar Saymum
-
