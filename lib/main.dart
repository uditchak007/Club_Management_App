
import 'package:flutter/material.dart';

void main() {
  runApp(const CampusConnectApp());
}

const blue = Color(0xFF2563EB);
const background = Color(0xFFF5F7FB);

class CampusConnectApp extends StatelessWidget {
  const CampusConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp must sit ABOVE the screen that opens dialogs/snackbars,
    // otherwise showDialog() has no Navigator in its context and fails.
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: background,
      ),
      home: const AppRoot(),
    );
  }
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  Map<String, dynamic>? currentUser;
  int selectedIndex = 0;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final enrollmentController = TextEditingController();
  final departmentController = TextEditingController();

  String loginRole = 'student';
  bool registering = false;
  bool hidePassword = true;

  final List<Map<String, dynamic>> students = [];
  final List<Map<String, dynamic>> clubs = [
    {
      'name': 'Coding Club',
      'description': 'Programming, coding competitions and technology.',
      'coordinator': 'Rahul Sharma',
      'category': 'Technology',
      'members': <String>[],
    },
    {
      'name': 'Dance Club',
      'description': 'Dance, performances and cultural activities.',
      'coordinator': 'Priya Verma',
      'category': 'Cultural',
      'members': <String>[],
    },
    {
      'name': 'Photography Club',
      'description': 'Photography, editing and creative projects.',
      'coordinator': 'Aman Singh',
      'category': 'Arts',
      'members': <String>[],
    },
    {
      'name': 'Sports Club',
      'description': 'Sports competitions and fitness activities.',
      'coordinator': 'Vikram Patel',
      'category': 'Sports',
      'members': <String>[],
    },
    {
      'name': 'Music Club',
      'description': 'Music, singing and musical performances.',
      'coordinator': 'Neha Gupta',
      'category': 'Cultural',
      'members': <String>[],
    },
  ];

  final List<Map<String, dynamic>> events = [
    {
      'name': 'Coding Competition',
      'club': 'Coding Club',
      'date': '25 December 2026',
      'venue': 'Computer Lab',
      'description': 'A college-level coding competition.',
      'participants': <String>[],
    },
    {
      'name': 'Dance Competition',
      'club': 'Dance Club',
      'date': '28 December 2026',
      'venue': 'College Auditorium',
      'description': 'Showcase your dancing talent.',
      'participants': <String>[],
    },
  ];

  final List<Map<String, dynamic>> requests = [];

  final List<Map<String, dynamic>> notices = [
    {
      'title': 'Welcome to CampusConnect',
      'message': 'Explore college clubs and participate in activities.',
      'date': '17 December 2026',
    },
    {
      'title': 'New Events Announced',
      'message': 'Check the events section for upcoming competitions.',
      'date': '17 December 2026',
    },
  ];

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    enrollmentController.dispose();
    departmentController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

// AUTHENTICATION

  void login() {
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage('Please enter email and password.');
      return;
    }

    if (loginRole == 'admin') {
      if (email == 'admin@campus.com' &&
          password == 'admin123') {
        setState(() {
          currentUser = {
            'name': 'College Admin',
            'email': email,
            'role': 'admin',
          };
          selectedIndex = 0;
        });
      } else {
        showMessage('Invalid admin credentials.');
      }
    } else {
      final found = students.where(
            (s) => s['email'] == email && s['password'] == password,
      );

      if (found.isEmpty) {
        showMessage('Account not found. Please register first.');
        return;
      }

      setState(() {
        currentUser = Map<String, dynamic>.from(found.first);
        selectedIndex = 0;
      });
    }
  }

  void registerStudent() {
    final name = nameController.text.trim();
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;
    final enrollment = enrollmentController.text.trim();
    final department = departmentController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        enrollment.isEmpty ||
        department.isEmpty) {
      showMessage('Please fill all registration fields.');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      showMessage('Please enter a valid email.');
      return;
    }

    if (password.length < 6) {
      showMessage('Password must contain at least 6 characters.');
      return;
    }

    if (students.any((s) => s['email'] == email)) {
      showMessage('This email is already registered.');
      return;
    }

    if (students.any((s) => s['enrollment'] == enrollment)) {
      showMessage('Enrollment number already exists.');
      return;
    }

    final student = {
      'name': name,
      'email': email,
      'password': password,
      'enrollment': enrollment,
      'department': department,
      'role': 'student',
    };

    setState(() {
      students.add(student);
      currentUser = Map<String, dynamic>.from(student);
      registering = false;
      selectedIndex = 0;
    });

    clearControllers();
    showMessage('Registration successful!');
  }

  void clearControllers() {
    emailController.clear();
    passwordController.clear();
    nameController.clear();
    enrollmentController.clear();
    departmentController.clear();
  }

  void logout() {
    setState(() {
      currentUser = null;
      selectedIndex = 0;
      registering = false;
      clearControllers();
    });
  }

// REUSABLE TEXT FIELD

  Widget inputField(
      String label,
      TextEditingController controller, {
        bool password = false,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        obscureText: password && hidePassword,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(
            password ? Icons.lock_outline : Icons.person_outline,
          ),
          suffixIcon: password
              ? IconButton(
            icon: Icon(
              hidePassword
                  ? Icons.visibility
                  : Icons.visibility_off,
            ),
            onPressed: () {
              setState(() => hidePassword = !hidePassword);
            },
          )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

// LOGIN AND REGISTRATION UI

  Widget authScreen() {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.school,
                    size: 75,
                    color: blue,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'CampusConnect',
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                      color: blue,
                    ),
                  ),
                  const Text(
                    'College Club Management System',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 30),

                  if (!registering) ...[
                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'student',
                          label: Text('Student'),
                          icon: Icon(Icons.person),
                        ),
                        ButtonSegment(
                          value: 'admin',
                          label: Text('Admin'),
                          icon: Icon(Icons.admin_panel_settings),
                        ),
                      ],
                      selected: {loginRole},
                      onSelectionChanged: (value) {
                        setState(() => loginRole = value.first);
                        clearControllers();
                      },
                    ),

                    const SizedBox(height: 24),
                    inputField('Email Address', emailController),
                    inputField(
                      'Password',
                      passwordController,
                      password: true,
                    ),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: blue,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: login,
                        child: const Text('Login'),
                      ),
                    ),

                    if (loginRole == 'student')
                      TextButton(
                        onPressed: () {
                          setState(() {
                            registering = true;
                            clearControllers();
                          });
                        },
                        child: const Text(
                          "New student? Create an account",
                        ),
                      ),

                    if (loginRole == 'admin')
                      const Padding(
                        padding: EdgeInsets.only(top: 15),
                        child: Text(
                          'Demo Admin Login:\n'
                              'admin@campus.com\n'
                              'Password: admin123',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                  ] else ...[
                    const Text(
                      'Student Registration',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 22),

                    inputField('Full Name', nameController),
                    inputField('College Email', emailController),
                    inputField(
                      'Password (minimum 6 characters)',
                      passwordController,
                      password: true,
                    ),
                    inputField(
                      'Enrollment Number',
                      enrollmentController,
                    ),
                    inputField(
                      'Department',
                      departmentController,
                    ),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: registerStudent,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: blue,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Create Account'),
                      ),
                    ),

                    TextButton(
                      onPressed: () {
                        setState(() {
                          registering = false;
                          clearControllers();
                        });
                      },
                      child: const Text('Back to Login'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

// REUSABLE DASHBOARD STAT CARD

  Widget statCard(String title, int value, IconData icon, Color color) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

// ADMIN DASHBOARD

  Widget adminDashboard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Welcome, Administrator!',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const Text(
          'Manage your college activities.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 20),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.15,
          children: [
            statCard('Total Clubs', clubs.length, Icons.groups, blue),
            statCard(
              'Students',
              students.length,
              Icons.people,
              Colors.green,
            ),
            statCard('Events', events.length, Icons.event, Colors.orange),
            statCard(
              'Pending Requests',
              requests.where((r) => r['status'] == 'Pending').length,
              Icons.pending_actions,
              Colors.purple,
            ),
          ],
        ),

        const SizedBox(height: 20),
        const Text(
          'Management',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        quickTile(
          'Manage Clubs',
          'Add, view and delete college clubs',
          Icons.groups,
          1,
        ),
        quickTile(
          'Manage Students',
          'View registered students',
          Icons.people,
          2,
        ),
        quickTile(
          'Membership Requests',
          'Approve or reject requests',
          Icons.assignment,
          2,
        ),
        quickTile(
          'Manage Events',
          'Create and manage college events',
          Icons.event,
          3,
        ),
        quickTile(
          'Announcements',
          'Publish important notices',
          Icons.campaign,
          4,
        ),
      ],
    );
  }

  Widget quickTile(
      String title,
      String subtitle,
      IconData icon,
      int page,
      ) {
    return Card(
      elevation: 0,
      child: ListTile(
        leading: Icon(icon, color: blue, size: 29),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => setState(() => selectedIndex = page),
      ),
    );
  }

// STUDENT DASHBOARD

  Widget studentDashboard() {
    final myClubs = clubs.where((club) {
      return (club['members'] as List).contains(currentUser!['email']);
    }).length;

    final myEvents = events.where((event) {
      return (event['participants'] as List)
          .contains(currentUser!['email']);
    }).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Hello, ${currentUser!['name']}!',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text(
          'Welcome to your college community.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 20),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.15,
          children: [
            statCard('Available Clubs', clubs.length, Icons.groups, blue),
            statCard('My Clubs', myClubs, Icons.group, Colors.green),
            statCard('Upcoming Events', events.length, Icons.event, Colors.orange),
            statCard('Registered Events', myEvents, Icons.check_circle, Colors.purple),
          ],
        ),

        const SizedBox(height: 20),
        const Text(
          'Explore College Activities',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        quickTile(
          'Explore Clubs',
          'Find and join college clubs',
          Icons.explore,
          1,
        ),
        quickTile(
          'Upcoming Events',
          'Discover college events',
          Icons.event,
          2,
        ),
        quickTile(
          'Announcements',
          'Read latest college updates',
          Icons.campaign,
          3,
        ),
      ],
    );
  }

// ADD DATA DIALOG

  Future<List<String>?> entryDialog(
      String title,
      List<String> fields,
      ) {
    return showDialog<List<String>>(
      context: context,
      builder: (_) => EntryDialog(title: title, fields: fields),
    );
  }

// CLUB MANAGEMENT

  Widget clubsPage() {
    final isAdmin = currentUser!['role'] == 'admin';

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (isAdmin)
          ElevatedButton.icon(
            onPressed: () async {
              final v = await entryDialog(
                'Add New Club',
                ['Club Name', 'Description', 'Coordinator', 'Category'],
              );

              if (v != null) {
                setState(() {
                  clubs.add({
                    'name': v[0],
                    'description': v[1],
                    'coordinator': v[2],
                    'category': v[3],
                    'members': <String>[],
                  });
                });
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Add New Club'),
          ),

        ...clubs.map((club) {
          final joined = (club['members'] as List)
              .contains(currentUser!['email']);

          final status = requests.firstWhere(
                (r) =>
            r['club'] == club['name'] &&
                r['email'] == currentUser!['email'],
            orElse: () => {'status': ''},
          )['status'];

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0xFFE8F0FF),
                        child: Icon(Icons.groups, color: blue),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          club['name'],
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (isAdmin)
                        IconButton(
                          onPressed: () {
                            setState(() => clubs.remove(club));
                          },
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(club['description']),
                  const SizedBox(height: 5),
                  Text(
                    'Coordinator: ${club['coordinator']}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  Text(
                    'Category: ${club['category']}',
                    style: const TextStyle(color: Colors.grey),
                  ),

                  if (!isAdmin) ...[
                    const SizedBox(height: 10),
                    if (joined)
                      const Chip(
                        label: Text('Member'),
                        avatar: Icon(Icons.check_circle),
                      )
                    else if (status == 'Pending')
                      const Chip(label: Text('Request Pending'))
                    else if (status == 'Rejected')
                        const Chip(label: Text('Request Rejected'))
                      else
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              requests.add({
                                'name': currentUser!['name'],
                                'email': currentUser!['email'],
                                'club': club['name'],
                                'status': 'Pending',
                              });
                            });
                            showMessage('Membership request submitted!');
                          },
                          child: const Text('Request to Join'),
                        ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

// EVENT MANAGEMENT

  Widget eventsPage() {
    final isAdmin = currentUser!['role'] == 'admin';

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (isAdmin)
          ElevatedButton.icon(
            onPressed: () async {
              final v = await entryDialog(
                'Create Event',
                ['Event Name', 'Club Name', 'Date', 'Venue', 'Description'],
              );

              if (v != null) {
                setState(() {
                  events.add({
                    'name': v[0],
                    'club': v[1],
                    'date': v[2],
                    'venue': v[3],
                    'description': v[4],
                    'participants': <String>[],
                  });
                });
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Create Event'),
          ),

        ...events.map((event) {
          final registered = (event['participants'] as List)
              .contains(currentUser!['email']);

          return Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFFFF0DB),
                child: Icon(Icons.event, color: Colors.orange),
              ),
              title: Text(
                event['name'],
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${event['club']}\n'
                    'Date: ${event['date']}\n'
                    'Venue: ${event['venue']}\n'
                    '${event['description']}',
              ),
              isThreeLine: true,
              trailing: isAdmin
                  ? IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  setState(() => events.remove(event));
                },
              )
                  : registered
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : IconButton(
                icon: const Icon(Icons.app_registration, color: blue),
                onPressed: () {
                  setState(() {
                    event['participants'].add(currentUser!['email']);
                  });
                  showMessage('Event registration successful!');
                },
              ),
            ),
          );
        }),
      ],
    );
  }

// MEMBERSHIP AND STUDENT MANAGEMENT

  Widget membersPage() {
    final isAdmin = currentUser!['role'] == 'admin';

    if (!isAdmin) {
      return ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Text(
            'My Membership Requests',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          ...requests.where((r) => r['email'] == currentUser!['email'])
              .map((r) => Card(
            child: ListTile(
              title: Text(r['club']),
              subtitle: Text('Status: ${r['status']}'),
            ),
          )),
          const SizedBox(height: 20),
          const Text(
            'My Registered Events',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          ...events.where((e) =>
              (e['participants'] as List).contains(currentUser!['email']))
              .map((e) => Card(
            child: ListTile(
              leading: const Icon(Icons.event),
              title: Text(e['name']),
              subtitle: Text(e['date']),
            ),
          )),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text(
          'Membership Requests',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        ...requests.map((request) {
          return Card(
            child: ListTile(
              title: Text(request['name']),
              subtitle: Text(
                '${request['club']}\nStatus: ${request['status']}',
              ),
              isThreeLine: true,
              trailing: request['status'] == 'Pending'
                  ? PopupMenuButton<String>(
                onSelected: (value) {
                  setState(() {
                    request['status'] = value;
                    if (value == 'Approved') {
                      final club = clubs.firstWhere(
                            (c) => c['name'] == request['club'],
                        orElse: () => {},
                      );
                      if (club.isNotEmpty &&
                          !(club['members'] as List)
                              .contains(request['email'])) {
                        club['members'].add(request['email']);
                      }
                    }
                  });
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'Approved',
                    child: Text('Approve'),
                  ),
                  PopupMenuItem(
                    value: 'Rejected',
                    child: Text('Reject'),
                  ),
                ],
              )
                  : Text(
                request['status'],
                style: const TextStyle(fontSize: 11),
              ),
            ),
          );
        }),

        const Divider(height: 35),
        const Text(
          'Registered Students',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),

        ...students.map((student) {
          return Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(student['name']),
              subtitle: Text(
                '${student['email']}\n'
                    '${student['enrollment']} • ${student['department']}',
              ),
              isThreeLine: true,
            ),
          );
        }),
      ],
    );
  }

// ANNOUNCEMENTS

  Widget noticesPage() {
    final isAdmin = currentUser!['role'] == 'admin';

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (isAdmin)
          ElevatedButton.icon(
            onPressed: () async {
              final v = await entryDialog(
                'Publish Announcement',
                ['Announcement Title', 'Message'],
              );

              if (v != null) {
                setState(() {
                  notices.insert(0, {
                    'title': v[0],
                    'message': v[1],
                    'date': DateTime.now().toString().substring(0, 10),
                  });
                });
                showMessage('Announcement published!');
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Publish Announcement'),
          ),

        ...notices.map((notice) {
          return Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFF1E9FF),
                child: Icon(Icons.campaign, color: Colors.purple),
              ),
              title: Text(
                notice['title'],
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${notice['message']}\n${notice['date']}',
              ),
              isThreeLine: true,
              trailing: isAdmin
                  ? IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  setState(() => notices.remove(notice));
                },
              )
                  : null,
            ),
          );
        }),
      ],
    );
  }

// PROFILE SCREEN

  Widget profilePage() {
    final user = currentUser!;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 50,
          backgroundColor: Color(0xFFE8F0FF),
          child: Icon(Icons.person, size: 60, color: blue),
        ),
        const SizedBox(height: 15),
        Center(
          child: Text(
            user['name'],
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Center(
          child: Chip(
            label: Text(user['role'].toString().toUpperCase()),
          ),
        ),
        const SizedBox(height: 25),
        profileTile('Email', user['email'], Icons.email),
        if (user['role'] == 'student') ...[
          profileTile(
            'Enrollment Number',
            user['enrollment'],
            Icons.badge,
          ),
          profileTile(
            'Department',
            user['department'],
            Icons.school,
          ),
        ],
        const SizedBox(height: 25),
        ElevatedButton.icon(
          onPressed: logout,
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(14),
          ),
        ),
      ],
    );
  }

  Widget profileTile(String title, String value, IconData icon) {
    return Card(
      elevation: 0,
      child: ListTile(
        leading: Icon(icon, color: blue),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }

  // MAIN APPLICATION SCREEN

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return authScreen();
    }

    final isAdmin = currentUser!['role'] == 'admin';

    final studentPages = [
      studentDashboard(),
      clubsPage(),
      eventsPage(),
      noticesPage(),
      profilePage(),
    ];

    final adminPages = [
      adminDashboard(),
      clubsPage(),
      membersPage(),
      eventsPage(),
      noticesPage(),
      profilePage(),
    ];

    final studentTitles = [
      'Home',
      'Explore Clubs',
      'Events',
      'Announcements',
      'My Profile',
    ];

    final adminTitles = [
      'Admin Dashboard',
      'Manage Clubs',
      'Students & Requests',
      'Manage Events',
      'Announcements',
      'Admin Profile',
    ];

    final pages = isAdmin ? adminPages : studentPages;
    final titles = isAdmin ? adminTitles : studentTitles;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          'CampusConnect',
          style: TextStyle(
            color: blue,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),

      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              titles[selectedIndex],
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(child: pages[selectedIndex]),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: isAdmin
            ? const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Clubs',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Students',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Events',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign),
            label: 'Notices',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ]
            : const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Clubs',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Events',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign),
            label: 'Notices',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// DIALOG WIDGET (owns and disposes its own controllers safely)

class EntryDialog extends StatefulWidget {
  final String title;
  final List<String> fields;

  const EntryDialog({super.key, required this.title, required this.fields});

  @override
  State<EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<EntryDialog> {
  late final List<TextEditingController> controllers;

  @override
  void initState() {
    super.initState();
    controllers = widget.fields.map((_) => TextEditingController()).toList();
  }

  @override
  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(widget.fields.length, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: controllers[i],
                decoration: InputDecoration(
                  labelText: widget.fields[i],
                  border: const OutlineInputBorder(),
                ),
              ),
            );
          }),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final values = controllers.map((c) => c.text.trim()).toList();
            if (values.any((v) => v.isEmpty)) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fill all fields first.')),
              );
              return;
            }
            Navigator.pop(context, values);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
