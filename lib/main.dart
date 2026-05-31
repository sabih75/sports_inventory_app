import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:sports_inventory_app/screens/admin/admin_chat_screen.dart';
import 'package:sports_inventory_app/screens/admin/admin_dashboard.dart';
import 'package:sports_inventory_app/screens/admin/roles/admin_manage_equipment_screen.dart';
import 'package:sports_inventory_app/screens/admin/roles/admin_view_requests_screen.dart';
import 'package:sports_inventory_app/screens/advisor/advisorReturnRequest.dart';
import 'package:sports_inventory_app/screens/advisor/advisor_approve_requests_screen.dart.dart';
import 'package:sports_inventory_app/screens/advisor/advisor_maintenance_requests_screen.dart';
import 'package:sports_inventory_app/screens/advisor/fine_list_screen.dart';
import 'package:sports_inventory_app/screens/advisor/issue_fine_screen.dart';
import 'package:sports_inventory_app/screens/advisor/student_report_maintenance_screen.dart';
import 'package:sports_inventory_app/screens/student/equipment_detail_screen.dart'
    show StudentViewEquipmentScreen;
import 'package:sports_inventory_app/screens/student/student_dashboard.dart';
import 'package:sports_inventory_app/screens/student/student_return_equipment.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/student/ShowUserIdScreen.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

void main() async {
  if (!kIsWeb) {
    await FirebaseMessaging.instance.setAutoInitEnabled(true);
  }
  runApp(const MyApp());
}

// Optional: Handle background messages
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("🔔 Handling background message: ${message.messageId}");
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase REST Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LoginScreen(),
      routes: {
        '/signup_screen': (context) => const SignUpScreen(),
        '/student_dashboard': (context) => const StudentDashboard(),
        '/admin_dashboard': (context) => const AdminDashboard(),
        'login_screen': (context) => const LoginScreen(),
        '/admin_communication': (context) => const AdminCommunicationPanel(),
        '/equipment_detail': (context) => const StudentViewEquipmentScreen(),
        '/equipmentInventory': (context) => const EquipmentInventoryScreen(),
        //'/request_tools': (context) => const RequestToolsScreen(),
        '/advisorApproveRequests': (context) =>
            const AdvisorApproveRequestsScreen(),
        '/report_maintenance': (context) =>
            const StudentReportMaintenanceScreen(),
        '/adminManageEquipment': (context) => const EquipmentInventoryScreen(),
        '/adminRequests': (context) => const AdminRequestsScreen(),
        '/return_equipment': (_) => const StudentReturnEquipmentScreen(),
        '/advisor_view_returns': (context) => const AdvisorViewReturnsScreen(),
        '/issueFine': (context) => const IssueFineScreen(),
        '/finesDetails': (context) => const FinesDetailsScreen(),
        '/advisor_maintenance': (context) => const AdvisorMaintenanceScreen(),
        // '/view_fines': (context) => const ViewFinesScreen(),
        '/login_screen': (context) => const LoginScreen(),
      },
    );
  }
}
