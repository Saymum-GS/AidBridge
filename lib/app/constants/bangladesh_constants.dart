import 'package:aidbridge/core/models/activity_log_item.dart';
import 'package:aidbridge/core/models/alert_item.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/models/checklist_item.dart';
import 'package:aidbridge/core/models/emergency_contact.dart';
import 'package:aidbridge/core/models/incident.dart';
import 'package:aidbridge/core/models/responder_assignment.dart';
import 'package:aidbridge/core/models/shelter.dart';
import 'package:aidbridge/core/utils/id_generator.dart';

class BangladeshConstants {
  static const city = 'Dhaka';
  static const country = 'Bangladesh';
  static const helpline = '999';

  static const neighborhoods = [
    'Dhanmondi',
    'Mohammadpur',
    'Mirpur',
    'Uttara',
    'Badda',
    'Gulshan',
    'Banani',
    'Rampura',
    'Jatrabari',
    'Tejgaon',
    'Lalbagh',
    'Keraniganj',
    'Savar',
    'Gazipur',
    'Banasree',
    'Kamrangirchar',
    'Shonir Akhra',
  ];

  static List<AppUser> seededUsers(DateTime now) => [
    AppUser(
      id: 'user_admin',
      fullName: 'Bornita Rahman',
      email: 'bornita@aidbridge.local',
      passwordHash: '',
      phoneNumber: '+8801722001001',
      role: UserRole.admin,
      responderStatus: ResponderStatus.available,
      neighborhood: 'Dhanmondi',
      notes: 'AidBridge owner and operations lead for the preview workspace.',
      isActive: true,
      isDemoAccount: true,
      createdAt: now.subtract(const Duration(days: 120)),
      lastSeenAt: now.subtract(const Duration(minutes: 14)),
    ),
    AppUser(
      id: 'user_coord',
      fullName: 'Farzana Kabir',
      email: 'farzana.ops@aidbridge.local',
      passwordHash: '',
      phoneNumber: '+8801722001002',
      role: UserRole.coordinator,
      responderStatus: ResponderStatus.available,
      neighborhood: 'Tejgaon',
      notes:
          'Coordinates volunteer dispatch, shelter support, and field handoffs.',
      isActive: true,
      isDemoAccount: true,
      createdAt: now.subtract(const Duration(days: 85)),
      lastSeenAt: now.subtract(const Duration(minutes: 11)),
    ),
    AppUser(
      id: 'user_resp',
      fullName: 'Rifat Hasan',
      email: 'rifat.field@aidbridge.local',
      passwordHash: '',
      phoneNumber: '+8801722001003',
      role: UserRole.responder,
      responderStatus: ResponderStatus.enRoute,
      neighborhood: 'Mirpur',
      notes:
          'Field responder focused on mobility support and first-response checks.',
      isActive: true,
      isDemoAccount: true,
      createdAt: now.subtract(const Duration(days: 62)),
      lastSeenAt: now.subtract(const Duration(minutes: 6)),
    ),
    AppUser(
      id: 'user_citizen',
      fullName: 'Nusrat Jahan',
      email: 'nusrat.citizen@aidbridge.local',
      passwordHash: '',
      phoneNumber: '+8801722001004',
      role: UserRole.citizen,
      responderStatus: ResponderStatus.offline,
      neighborhood: 'Rampura',
      notes:
          'Community member using AidBridge for alerts, contacts, and preparedness tracking.',
      isActive: true,
      isDemoAccount: true,
      createdAt: now.subtract(const Duration(days: 41)),
      lastSeenAt: now.subtract(const Duration(hours: 1, minutes: 40)),
    ),
    AppUser(
      id: 'user_resp_02',
      fullName: 'Saif Mahmud',
      email: 'saif.ready@aidbridge.local',
      passwordHash: '',
      phoneNumber: '+8801722001005',
      role: UserRole.responder,
      responderStatus: ResponderStatus.available,
      neighborhood: 'Banasree',
      notes:
          'Volunteer responder available for transport, shelter intake, and welfare checks.',
      isActive: true,
      isDemoAccount: true,
      createdAt: now.subtract(const Duration(days: 54)),
      lastSeenAt: now.subtract(const Duration(minutes: 29)),
    ),
  ];

  static List<Incident> seededIncidents(DateTime now) => [
    Incident(
      id: 'inc_001',
      title: 'Flooded access road near Mirpur 10',
      description:
          'Continuous rain has pushed water over the service lane beside the market. Families need dry access toward the clinic and nearby school shelter.',
      location: 'Circle 10 service road',
      neighborhood: 'Mirpur',
      category: IncidentCategory.flood,
      status: IncidentStatus.dispatched,
      priority: IncidentPriority.high,
      reportedByUserId: 'user_citizen',
      assignedResponderId: 'user_resp',
      createdAt: now.subtract(const Duration(hours: 5, minutes: 20)),
      updatedAt: now.subtract(const Duration(minutes: 58)),
      affectedPeople: 26,
      contactPhone: '+8801722333001',
      isSosLinked: false,
      tags: const ['Flood', 'Access route', 'Community support'],
    ),
    Incident(
      id: 'inc_002',
      title: 'Electrical smoke beside Karwan Bazar cold storage',
      description:
          'Shop owners reported smoke and a brief power cut in a narrow service lane. Crowd control and a clear fire lane are needed while the source is checked.',
      location: 'Cold storage side lane',
      neighborhood: 'Tejgaon',
      category: IncidentCategory.fire,
      status: IncidentStatus.inProgress,
      priority: IncidentPriority.critical,
      reportedByUserId: 'user_coord',
      assignedResponderId: 'user_resp_02',
      createdAt: now.subtract(const Duration(hours: 7, minutes: 10)),
      updatedAt: now.subtract(const Duration(minutes: 34)),
      affectedPeople: 18,
      contactPhone: '+8801722333002',
      isSosLinked: false,
      tags: const ['Fire lane', 'Electrical risk', 'Market block'],
    ),
    Incident(
      id: 'inc_003',
      title: 'Wind damage at Banasree community lane',
      description:
          'Roof sheets loosened after a squall and debris is scattered near a narrow lane. Neighbors requested a safety perimeter and temporary assistance for two families.',
      location: 'Block C community lane',
      neighborhood: 'Banasree',
      category: IncidentCategory.storm,
      status: IncidentStatus.verified,
      priority: IncidentPriority.medium,
      reportedByUserId: 'user_citizen',
      assignedResponderId: '',
      createdAt: now.subtract(const Duration(hours: 9, minutes: 15)),
      updatedAt: now.subtract(const Duration(hours: 3, minutes: 10)),
      affectedPeople: 7,
      contactPhone: '+8801722333003',
      isSosLinked: false,
      tags: const ['Storm', 'Shelter referral'],
    ),
    Incident(
      id: 'inc_004',
      title: 'Medicine delivery blocked near Keraniganj ferry approach',
      description:
          'A patient escort reported traffic gridlock and a broken pickup van near the approach road. Urgent medicine needs a safer handoff route.',
      location: 'Ferry access road',
      neighborhood: 'Keraniganj',
      category: IncidentCategory.medical,
      status: IncidentStatus.reported,
      priority: IncidentPriority.high,
      reportedByUserId: 'user_citizen',
      assignedResponderId: '',
      createdAt: now.subtract(const Duration(hours: 2, minutes: 18)),
      updatedAt: now.subtract(const Duration(hours: 2, minutes: 18)),
      affectedPeople: 1,
      contactPhone: '+8801722333004',
      isSosLinked: false,
      tags: const ['Medical', 'Delivery', 'Traffic'],
    ),
  ];

  static List<Shelter> seededShelters(DateTime now) => [
    Shelter(
      id: 'shelter_001',
      name: 'Mirpur Community Care Hub',
      address: 'Section 11 civic center, Mirpur, Dhaka',
      neighborhood: 'Mirpur',
      contactPerson: 'Ward support desk',
      phoneNumber: '+8801722444001',
      capacity: 140,
      occupancy: 88,
      status: ShelterStatus.open,
      notes:
          'Preview shelter with dry sleeping mats, phone charging, and drinking water.',
      isDemoData: true,
      updatedAt: now.subtract(const Duration(hours: 2, minutes: 45)),
    ),
    Shelter(
      id: 'shelter_002',
      name: 'Banasree Relief Hall',
      address: 'Block C school annex, Banasree, Dhaka',
      neighborhood: 'Banasree',
      contactPerson: 'Community volunteer desk',
      phoneNumber: '+8801722444002',
      capacity: 90,
      occupancy: 74,
      status: ShelterStatus.open,
      notes:
          'Suitable for overnight family support with separate queueing lanes.',
      isDemoData: true,
      updatedAt: now.subtract(const Duration(hours: 1, minutes: 25)),
    ),
    Shelter(
      id: 'shelter_003',
      name: 'Uttara Transit Shelter',
      address: 'Sector 7 ward office, Uttara, Dhaka',
      neighborhood: 'Uttara',
      contactPerson: 'Transit intake team',
      phoneNumber: '+8801722444003',
      capacity: 110,
      occupancy: 102,
      status: ShelterStatus.full,
      notes:
          'Near capacity and prioritizing short-stay arrivals and medical transfers.',
      isDemoData: true,
      updatedAt: now.subtract(const Duration(hours: 1, minutes: 5)),
    ),
    Shelter(
      id: 'shelter_004',
      name: 'Kamrangirchar Support Center',
      address: 'Riverside training hall, Kamrangirchar, Dhaka',
      neighborhood: 'Kamrangirchar',
      contactPerson: 'Facilities team',
      phoneNumber: '+8801722444004',
      capacity: 70,
      occupancy: 0,
      status: ShelterStatus.maintenance,
      notes:
          'Temporarily paused while backup power and water filters are checked.',
      isDemoData: true,
      updatedAt: now.subtract(const Duration(hours: 6, minutes: 20)),
    ),
  ];

  static List<AlertItem> seededAlerts(DateTime now) => [
    AlertItem(
      id: 'alert_001',
      title: 'Heavy rain advisory for low-lying roads',
      message:
          'Expect slower movement in Mirpur, Rampura, and Shonir Akhra during evening rainfall. Share dry-route guidance before dispatching support.',
      severity: AlertSeverity.warning,
      audience: AlertAudience.all,
      areaFocus: 'Central and eastern Dhaka',
      createdByUserId: 'user_coord',
      createdAt: now.subtract(const Duration(hours: 3, minutes: 45)),
      isActive: true,
      isDemoData: true,
    ),
    AlertItem(
      id: 'alert_002',
      title: 'Open lane notice for market fire response',
      message:
          'Keep service lanes open for emergency access around Tejgaon market blocks and nearby storage alleys until the smoke check is complete.',
      severity: AlertSeverity.critical,
      audience: AlertAudience.citizens,
      areaFocus: 'Tejgaon market corridor',
      createdByUserId: 'user_admin',
      createdAt: now.subtract(const Duration(hours: 6, minutes: 20)),
      isActive: true,
      isDemoData: true,
    ),
    AlertItem(
      id: 'alert_003',
      title: 'Volunteer briefing for evening mobile team',
      message:
          'Responder check-in is due before 7 PM. Confirm fuel, first-aid stock, and route coverage before leaving the coordination point.',
      severity: AlertSeverity.info,
      audience: AlertAudience.responders,
      areaFocus: 'Operations desk',
      createdByUserId: 'user_coord',
      createdAt: now.subtract(const Duration(hours: 1, minutes: 10)),
      isActive: true,
      isDemoData: true,
    ),
  ];

  static List<ResponderAssignment> seededAssignments(DateTime now) => [
    ResponderAssignment(
      id: 'assign_001',
      incidentId: 'inc_001',
      responderUserId: 'user_resp',
      coordinatorUserId: 'user_coord',
      status: AssignmentStatus.enRoute,
      note: 'Carry rope barriers, boots, and first-aid supplies.',
      assignedAt: now.subtract(const Duration(hours: 4, minutes: 50)),
      updatedAt: now.subtract(const Duration(minutes: 52)),
    ),
    ResponderAssignment(
      id: 'assign_002',
      incidentId: 'inc_002',
      responderUserId: 'user_resp_02',
      coordinatorUserId: 'user_coord',
      status: AssignmentStatus.onSite,
      note: 'Check generator access and keep the north lane clear.',
      assignedAt: now.subtract(const Duration(hours: 6, minutes: 5)),
      updatedAt: now.subtract(const Duration(minutes: 31)),
    ),
  ];

  static List<EmergencyContact> seededContacts(DateTime now) => [
    EmergencyContact(
      id: 'contact_001',
      ownerUserId: 'user_citizen',
      name: 'National Emergency Service',
      relation: 'Hotline',
      phoneNumber: '999',
      notes: 'Primary emergency hotline across Bangladesh.',
      isPrimary: true,
      isSystemDefault: true,
      createdAt: now.subtract(const Duration(days: 18)),
    ),
    EmergencyContact(
      id: 'contact_002',
      ownerUserId: 'user_citizen',
      name: 'Farzana Apu',
      relation: 'Relative',
      phoneNumber: '+8801722555002',
      notes: 'Trusted family contact for pickup coordination in Rampura.',
      isPrimary: false,
      isSystemDefault: false,
      createdAt: now.subtract(const Duration(days: 11)),
    ),
  ];

  static List<ChecklistItem> seededChecklist(DateTime now) => [
    ChecklistItem(
      id: 'check_001',
      ownerUserId: 'user_citizen',
      title: 'Keep dry food and safe water ready',
      detail:
          'Store enough essentials for at least two days during heavy rain or outages.',
      category: 'Essentials',
      isCompleted: true,
      updatedAt: now.subtract(const Duration(days: 2, hours: 3)),
    ),
    ChecklistItem(
      id: 'check_002',
      ownerUserId: 'user_citizen',
      title: 'Charge phone and backup light',
      detail:
          'Keep your phone, torch, and power bank charged before evening storms.',
      category: 'Power',
      isCompleted: true,
      updatedAt: now.subtract(const Duration(days: 1, hours: 4)),
    ),
    ChecklistItem(
      id: 'check_003',
      ownerUserId: 'user_citizen',
      title: 'Save shelter route and pickup point',
      detail:
          'Review the nearest open shelter and agree on a family meetup location.',
      category: 'Shelter route',
      isCompleted: false,
      updatedAt: now.subtract(const Duration(hours: 10)),
    ),
    ChecklistItem(
      id: 'check_004',
      ownerUserId: 'user_citizen',
      title: 'Pack medicines, NID copy, and cash',
      detail:
          'Keep health essentials and identity papers in a dry pouch for quick movement.',
      category: 'Medical',
      isCompleted: false,
      updatedAt: now.subtract(const Duration(hours: 5)),
    ),
  ];

  static List<ActivityLogItem> seededActivity(DateTime now) => [
    ActivityLogItem(
      id: IdGenerator.generate(prefix: 'log'),
      entityId: 'inc_001',
      entityType: 'incident',
      title: 'Mirpur access road case dispatched',
      description:
          'Farzana Kabir assigned Rifat Hasan to the flooded access route near Mirpur 10.',
      actorUserId: 'user_coord',
      actorName: 'Farzana Kabir',
      activityType: ActivityType.assignment,
      timestamp: now.subtract(const Duration(hours: 4, minutes: 48)),
      importance: 'high',
      locationLabel: 'Mirpur',
    ),
    ActivityLogItem(
      id: IdGenerator.generate(prefix: 'log'),
      entityId: 'alert_001',
      entityType: 'alert',
      title: 'Rain advisory published',
      description:
          'Bornita Rahman approved a low-lying road advisory for evening movement.',
      actorUserId: 'user_admin',
      actorName: 'Bornita Rahman',
      activityType: ActivityType.alert,
      timestamp: now.subtract(const Duration(hours: 3, minutes: 40)),
      importance: 'medium',
      locationLabel: 'Dhaka',
    ),
    ActivityLogItem(
      id: IdGenerator.generate(prefix: 'log'),
      entityId: 'shelter_003',
      entityType: 'shelter',
      title: 'Uttara shelter nearing full capacity',
      description:
          'Transit intake updated occupancy to 102 of 110 beds and slowed new arrivals.',
      actorUserId: 'user_coord',
      actorName: 'Farzana Kabir',
      activityType: ActivityType.shelter,
      timestamp: now.subtract(const Duration(hours: 1, minutes: 2)),
      importance: 'medium',
      locationLabel: 'Uttara',
    ),
  ];
}
