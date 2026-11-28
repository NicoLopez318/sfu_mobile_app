import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'auth.dart';
import 'style.dart';

const sections = ['Dashboard', 'Tuition Discount', 'Profile', 'Settings'];
const sectionIcons = [
  Icons.dashboard,
  Icons.local_activity,
  Icons.contact_page,
  Icons.settings,
];

// Local sample figures only. The total is calculated from the same fee rows.
class Fee {
  const Fee(this.name, this.original);
  final String name;
  final int original;
  int get discount => (original * .30).round();
  int get balance => original - discount;
}

const fees = [
  Fee('Tuition fee', 20000),
  Fee('Laboratory', 5000),
  Fee('Other fees', 3500),
];
int get originalTotal => fees.fold(0, (sum, fee) => sum + fee.original);
int get discountTotal => fees.fold(0, (sum, fee) => sum + fee.discount);
int get remainingTotal => originalTotal - discountTotal;
String money(int value) =>
    '₱${value.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

class Portal extends StatefulWidget {
  const Portal({super.key});
  @override
  State<Portal> createState() => _PortalState();
}

class _PortalState extends State<Portal> {
  int page = 0;
  Uint8List? profilePhoto;
  bool choosingPhoto = false;

  Future<void> changePhoto() async {
    if (choosingPhoto) return;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      notice(
        context,
        'Profile photo selection is currently available on Android.',
      );
      return;
    }
    setState(() => choosingPhoto = true);
    try {
      final bytes = await const MethodChannel('sfu/photos')
          .invokeMethod<Uint8List>('pickProfilePhoto');
      if (!mounted || bytes == null) return;
      setState(() => profilePhoto = bytes);
      notice(context, 'Profile photo updated for this session.');
    } on PlatformException catch (error) {
      if (mounted) {
        notice(context, error.message ?? 'Unable to select your photo.');
      }
    } on MissingPluginException {
      if (mounted) {
        notice(context, 'Stop and restart the app to enable photo selection.');
      }
    } finally {
      if (mounted) setState(() => choosingPhoto = false);
    }
  }

  String fullName = 'FrancoDonia Fernandez';
  String email = 'dev.fernandez@gmail.com';
  String phone = '+639162071593';
  String address = 'Urdaneta City, Pangasinan';
  List<bool> savedPreferences = [true, true];
  List<bool> preferences = [true, true];
  bool get dirty =>
      preferences[0] != savedPreferences[0] ||
      preferences[1] != savedPreferences[1];
  Widget gap([double height = 12]) => SizedBox(height: height);
  Text title(String text, {double size = 14, Color color = Colors.white}) =>
      Text(
        text,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      );
  Widget badge(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: green.withValues(alpha: .12),
      border: Border.all(color: green),
      borderRadius: BorderRadius.circular(5),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle_outline, color: green, size: 18),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(color: green, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
  void dialog(String heading, Widget content) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(heading),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(child: content),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
  void go(int index) => setState(() => page = index);
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: page >= 2 ? profileBackground : background,
    appBar: AppBar(
      toolbarHeight: 60,
      automaticallyImplyLeading: false,
      titleSpacing: 12,
      title: Row(
        children: [
          Image.asset('assets/ui/school-logo.png', width: 36, height: 52),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              'Scholarship Portal',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1),
      ),
      actions: [
        Builder(
          builder: (context) => IconButton(
            tooltip: 'Open navigation',
            onPressed: () => Scaffold.of(context).openEndDrawer(),
            icon: const Icon(Icons.menu),
          ),
        ),
        const SizedBox(width: 14),
      ],
    ),
    endDrawer: Drawer(
      backgroundColor: background,
      width: 300,
      child: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: 'Close navigation',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
            for (var i = 0; i < sections.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: ListTile(
                  leading: Icon(sectionIcons[i], size: 30, color: Colors.white),
                  title: Text(
                    sections[i].toUpperCase(),
                    style: const TextStyle(fontSize: 15),
                  ),
                  selected: page == i,
                  selectedTileColor: blue.withValues(alpha: .12),
                  onTap: () {
                    Navigator.pop(context);
                    go(i);
                  },
                ),
              ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red, size: 34),
              title: const Text('Log out', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute<void>(builder: (_) => const AuthPage()),
                  (_) => false,
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title(sections[page], size: 14),
                  gap(6),
                  Caption(
                    [
                      'Your scholarship and tuition summary at a glance.',
                      'See how your scholarship changes your tuition.',
                      'View and manage your student information.',
                      'Manage your portal preferences and account.',
                    ][page],
                  ),
                ],
              ),
            ),
            gap(12),
            ...switch (page) {
              0 => dashboard(),
              1 => tuition(),
              2 => profile(),
              _ => settings(),
            },
          ],
        ),
      ),
    ),
  );
  List<Widget> dashboard() => [
    PortalCard(
      padding: 30,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title('CURRENT TUITION'),
          gap(14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              money(remainingTotal),
              style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w700),
            ),
          ),
          gap(12),
          badge('Discount Applied'),
          gap(14),
          const Caption('1st Semester · AY 2026–2027'),
        ],
      ),
    ),
    gap(),
    LayoutBuilder(
      builder: (context, constraints) {
        final cards = [
          metric('TUITION DISCOUNT', '30%', amber),
          metric('SCHOLARSHIP SAVINGS', money(discountTotal), Colors.white),
        ];
        if (constraints.maxWidth < 330 ||
            MediaQuery.textScalerOf(context).scale(1) > 1.2) {
          return Column(children: [cards[0], gap(), cards[1]]);
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 14),
              Expanded(child: cards[1]),
            ],
          ),
        );
      },
    ),
    gap(),
    metric('ORIGINAL TUITION', money(originalTotal), Colors.white),
    gap(),
    PortalCard(
      padding: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Caption('SCHOLARSHIP STATUS'),
          gap(14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title('Hoarder', size: 30, color: amber),
                    const Caption('3 years discounted'),
                    gap(12),
                    badge('Active'),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Image.asset('assets/ui/hoarder.png', height: 135),
              ),
            ],
          ),
          const Divider(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: title('Achievement Level', size: 12, color: amber),
              ),
              title('85%', size: 14),
            ],
          ),
          gap(12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: const LinearProgressIndicator(
              value: .85,
              minHeight: 8,
              color: Color(0xFF25205C),
              backgroundColor: Colors.white,
            ),
          ),
          gap(20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: scholarshipDetails,
              child: const Text('VIEW SCHOLARSHIPS'),
            ),
          ),
        ],
      ),
    ),
  ];
  Widget metric(String label, String value, Color color) => PortalCard(
    padding: 14,
    radius: 17,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Caption(label),
        gap(8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
  void scholarshipDetails() => dialog(
    'Scholarship details',
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        badge('Active scholar'),
        gap(16),
        title('Tuition Fee Discount · 30%'),
        gap(8),
        const Caption('1st Semester · AY 2026–2027'),
        gap(),
        const Text('Application status: Processed'),
        gap(8),
        const Caption(
          'Your discount has been applied to the tuition breakdown. Applications and requirement reviews are handled by the SFU office.',
        ),
        gap(18),
        title('Application progress'),
        gap(10),
        for (final status in [
          'Submitted',
          'Requirements completed',
          'Validated',
          'Endorsed',
          'Processed',
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: green, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(status)),
              ],
            ),
          ),
      ],
    ),
  );
  List<Widget> tuition() => [
    Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
      child: title('TUITION BREAKDOWN'),
    ),
    for (final fee in fees) ...[
      feeCard(fee.name.toUpperCase(), fee.original, fee.discount, fee.balance),
      gap(8),
    ],
    feeCard('TOTAL', originalTotal, discountTotal, remainingTotal, total: true),
  ];
  Widget feeCard(
    String label,
    int original,
    int discount,
    int balance, {
    bool total = false,
  }) => PortalCard(
    padding: 24,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Caption(label),
        gap(20),
        LayoutBuilder(
          builder: (context, box) {
            final cells = [
              feeCell('ORIGINAL', money(original)),
              feeCell('DISCOUNT', '-${money(discount)}', color: green),
              feeCell('AFTER DISCOUNT', money(balance), prominent: total),
            ];
            if (box.maxWidth < 270 ||
                MediaQuery.textScalerOf(context).scale(1) > 1.2) {
              return Column(
                children: [
                  for (var i = 0; i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: cells[i],
                    ),
                ],
              );
            }
            return IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(child: cells[0]),
                  const VerticalDivider(width: 14),
                  Expanded(child: cells[1]),
                  const VerticalDivider(width: 14),
                  Expanded(child: cells[2]),
                ],
              ),
            );
          },
        ),
      ],
    ),
  );
  Widget feeCell(
    String label,
    String value, {
    Color color = Colors.white,
    bool prominent = false,
  }) => Column(
    children: [
      Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
      ),
      gap(18),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          style: TextStyle(
            fontSize: prominent ? 21 : 12,
            fontWeight: prominent ? FontWeight.w700 : FontWeight.w500,
            color: color,
          ),
        ),
      ),
    ],
  );
  List<Widget> profile() => [
    PortalCard(
      padding: 26,
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, box) => Wrap(
              spacing: 16,
              runSpacing: 16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CircleAvatar(
                  radius: box.maxWidth < 300 ? 48 : 65,
                  backgroundColor: const Color(0xFFD9D9D9),
                  backgroundImage: profilePhoto == null
                      ? const AssetImage('assets/ui/avatar.png')
                      : MemoryImage(profilePhoto!),
                ),
                SizedBox(
                  width: box.maxWidth < 300 ? box.maxWidth : box.maxWidth - 148,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      title(
                        fullName == 'FrancoDonia Fernandez'
                            ? 'Franco Fernandez'
                            : fullName,
                        size: 16,
                      ),
                      gap(8),
                      const Caption('BS Information Technology · 3rd Year'),
                      gap(5),
                      const Caption('Student ID: 2023-2636'),
                      const Divider(height: 28),
                      const Caption('AY 2026–2027 · 1st Semester'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          gap(20),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: choosingPhoto ? null : changePhoto,
                icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                label: Text(choosingPhoto ? 'Opening?' : 'Change Photo'),
              ),
              badge('Active Scholar'),
            ],
          ),
        ],
      ),
    ),
    gap(14),
    PortalCard(
      glow: true,
      child: Column(
        children: [
          Image.asset('assets/ui/hoarder.png', height: 130),
          title('Hoarder', size: 44, color: amber),
          const Caption('3 years discounted'),
        ],
      ),
    ),
    gap(14),
    infoCard(
      'PERSONAL INFORMATION',
      {
        'Full Name': fullName,
        'University Email': email,
        'Mobile Number': phone,
        'Address': address,
      },
      action: OutlinedButton(
        onPressed: editProfile,
        child: const Text('EDIT INFORMATION'),
      ),
    ),
    gap(8),
    infoCard('ACADEMIC INFORMATION', {
      'Program': 'BS Information Technology',
      'Year Level': '3rd Year',
      'Academic Year': '2026–2027',
      'Semester': '1st Semester',
    }, footer: 'Academic information is read only.'),
    gap(8),
    PortalCard(
      glow: true,
      padding: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [title('RANKINGS'), gap(24), rankTracker()],
      ),
    ),
  ];
  Widget rankTracker() => Semantics(
    label: 'Scholarship rank: Hoarder, 3 years. Saver and Amasser completed. Stockpiler upcoming.',
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: Opacity(
                  opacity: i == 3 ? .35 : 1,
                  child: Image.asset(
                    'assets/ui/${['saver', 'amasser', 'hoarder', 'stockpiler'][i]}.png',
                    height: i == 2 ? 76 : 60,
                  ),
                ),
              ),
          ],
        ),
        gap(16),
        LayoutBuilder(
          builder: (context, constraints) => SizedBox(
            height: 20,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: constraints.maxWidth / 8,
                  right: constraints.maxWidth / 8,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Container(height: 4, color: green),
                      ),
                      Expanded(child: Container(height: 4, color: Colors.grey)),
                    ],
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < 4; i++)
                      Expanded(
                        child: Center(
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Color(0xFF050D1D),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              i < 2 ? Icons.check_circle : Icons.circle,
                              size: i == 2 ? 20 : 16,
                              color: i < 2
                                  ? green
                                  : i == 2
                                  ? amber
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        gap(8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      ['SAVER', 'AMASSER', 'HOARDER', 'STOCKPILER'][i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: i == 2 ? amber : muted,
                      ),
                    ),
                    Caption('${i + 1} ${i == 0 ? 'year' : 'years'}', size: 11),
                  ],
                ),
              ),
          ],
        ),
      ],
    ),
  );

  Widget infoCard(
    String heading,
    Map<String, String> values, {
    Widget? action,
    String? footer,
  }) => PortalCard(
    glow: true,
    padding: 26,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title(heading),
        gap(22),
        for (final entry in values.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 22),
            child: LayoutBuilder(
              builder: (context, box) => box.maxWidth < 290
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Caption(entry.key), gap(6), Text(entry.value)],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: Caption(entry.key)),
                        Expanded(
                          flex: 3,
                          child: Text(
                            entry.value,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        const Divider(),
        gap(10),
        if (action != null) Center(child: action),
        if (footer != null) Caption(footer),
      ],
    ),
  );
  Future<void> editProfile() async {
    final values = [
      fullName,
      email,
      phone,
      address,
    ].map((text) => TextEditingController(text: text)).toList();
    final key = GlobalKey<FormState>();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit information'),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: Form(
              key: key,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 4; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: TextFormField(
                        controller: values[i],
                        decoration: InputDecoration(
                          labelText: [
                            'Full Name',
                            'University Email',
                            'Mobile Number',
                            'Address',
                          ][i],
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'This field is required';
                          }
                          if (i == 1 &&
                              !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                  .hasMatch(value.trim())) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result == true && mounted) {
      setState(() {
        fullName = values[0].text.trim();
        email = values[1].text.trim();
        phone = values[2].text.trim();
        address = values[3].text.trim();
      });
    }
    // Dialog routes finish their exit animation before controllers are disposed.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    for (final value in values) {
      value.dispose();
    }
  }

  List<Widget> settings() => [
    PortalCard(
      padding: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title('UPDATE PREFERENCES'),
          gap(20),
          preference(0, Icons.sell_outlined, 'Tuition discount updates'),
          const Divider(),
          preference(1, Icons.mail_outline, 'Email alerts'),
        ],
      ),
    ),
    gap(),
    PortalCard(
      padding: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title('ACCOUNT SECURITY'),
          gap(24),
          securityRow(
            Icons.lock_outline,
            'Password',
            'Last changed June 18, 2026',
          ),
          const Divider(height: 26),
          securityRow(
            Icons.shield_outlined,
            'Two-step verification',
            'ENABLED',
            enabled: true,
          ),
          gap(24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => notice(
                  context,
                  'Password changes will be available when account services are connected.',
                ),
                child: const Text('CHANGE PASSWORD'),
              ),
              OutlinedButton(
                onPressed: () => dialog(
                  'Account security',
                  const Text(
                    'Two-step verification is shown as a sample status. Security settings will be connected to the account service later.',
                  ),
                ),
                child: const Text('MANAGE SECURITY'),
              ),
            ],
          ),
        ],
      ),
    ),
    gap(),
    Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        FilledButton(
          onPressed: () {
            setState(() => savedPreferences = List.of(preferences));
            notice(context, 'Preferences saved for this session.');
          },
          child: const Text('SAVE CHANGES'),
        ),
        OutlinedButton(
          onPressed: () =>
              setState(() => preferences = List.of(savedPreferences)),
          child: const Text('CANCEL'),
        ),
      ],
    ),
    gap(12),
    Center(
      child: Text(
        dirty ? 'Unsaved changes' : 'All changes saved',
        style: TextStyle(color: dirty ? amber : green, fontSize: 11),
      ),
    ),
  ];
  Widget preference(int index, IconData icon, String label) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      children: [
        Icon(icon, size: 26),
        const SizedBox(width: 16),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
        const SizedBox(width: 6),
        Switch(
          value: preferences[index],
          activeTrackColor: electric,
          activeThumbColor: Colors.white,
          onChanged: (v) => setState(() => preferences[index] = v),
        ),
        Text(
          preferences[index] ? 'ON' : 'OFF',
          style: const TextStyle(fontSize: 11),
        ),
      ],
    ),
  );
  Widget securityRow(
    IconData icon,
    String label,
    String status, {
    bool enabled = false,
  }) => Row(
    children: [
      Icon(icon, size: 25),
      const SizedBox(width: 16),
      Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
      const SizedBox(width: 12),
      Flexible(
        child: Text(
          status,
          style: TextStyle(color: enabled ? green : muted, fontSize: 11),
        ),
      ),
    ],
  );
}
