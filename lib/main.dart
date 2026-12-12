import 'dart:async';
import 'dart:typed_data';
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

// ======================= WARNA & KONSTANTA =======================
const kPlum = Color(0xFF3B1730);
const kCrimson = Color(0xFFC21E56);
const kCard = Color(0xFFFCEFF8);
const kBorder = Color(0xFFE9A9CF);
const kSide = Color(0xFFFFF3FA);
const kBtn = Color(0xFFEFB0C8);
const kMuted = Color(0xFF8A6F80);
const kHead = Color(0xFFF3D3E6);

const kBulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
];
const kLogoPath = 'assets/logo.png';
// true  = logo.png sudah berisi huruf G + tulisan "Glowra"
// false = logo.png hanya lambang G, tulisan "Glowra" ditambah lewat kode
const kLogoWithText = true;
// Navigasi bawah gaya aplikasi mobile
const kBottomNavAlways = true; // true = bar bawah juga muncul di layar lebar
const kShowSidebar = false; // true = sidebar kiri tetap ditampilkan di layar lebar
const kLabel = TextStyle(fontWeight: FontWeight.w600, fontSize: 14);

// ======================= MODEL & STATE =======================
class Customer {
  String nama, telp, email, alamat;
  Customer(this.nama, this.telp, this.email, this.alamat);
}

class Paket {
  final String nama, jenis, deskripsi, durasi, gambar;
  final int harga;
  Paket(this.nama, this.jenis, this.deskripsi, this.harga, this.durasi,
      [this.gambar = '']);
}

// 7 paket tetap Glowra
List<Paket> defaultPaket() => [
      Paket(
          'Makeup Wedding Premium',
          'Wedding',
          'Makeup pengantin lengkap, hairdo/hijab do, bulu mata, touch up saat acara, dan konsultasi sebelum hari H',
          3500000,
          '4 jam',
          'wedding-premium.jpg'),
      Paket(
          'Makeup Akad Nikah',
          'Wedding',
          'Makeup natural elegan untuk akad, hijab do atau hairdo sederhana, dan bulu mata',
          1800000,
          '3 jam',
          'akad-nikah.jpg'),
      Paket(
          'Makeup Wisuda',
          'Graduation',
          'Makeup fresh dan tahan lama untuk wisuda, hairdo atau hijab do, dan bulu mata',
          500000,
          '2 jam',
          'wisuda.jpg'),
      Paket(
          'Makeup Party Glam',
          'Party',
          'Makeup glamor untuk pesta dan ulang tahun, hairdo, bulu mata, dan glitter accent',
          650000,
          '2 jam',
          'party-glam.png'),
      Paket(
          'Makeup Prewedding',
          'Prewedding',
          'Makeup tahan kamera untuk sesi foto, dua kali ganti look, dan touch up selama pemotretan',
          1500000,
          '3 jam',
          'prewedding.jpg'),
      Paket(
          'Makeup Lamaran',
          'Engagement',
          'Makeup soft glam untuk acara lamaran, hijab do atau hairdo, dan bulu mata',
          1200000,
          '3 jam',
          'lamaran.png'),
      Paket(
          'Makeup Harian Natural',
          'Natural',
          'Makeup natural untuk kegiatan sehari-hari, kantor, atau foto produk, tanpa hairdo',
          250000,
          '1 jam',
          'natural.jpg'),
    ];

class Booking {
  final Customer pelanggan;
  final Paket paket;
  final DateTime tanggal;
  final String jam, lokasi, metode, statusBayar, catatan;
  final int total, dibayar;
  String statusBooking;
  Booking({
    required this.pelanggan,
    required this.paket,
    required this.tanggal,
    required this.jam,
    required this.lokasi,
    required this.metode,
    required this.statusBayar,
    required this.catatan,
    required this.total,
    required this.dibayar,
    required this.statusBooking,
  });
  int get sisa => (total - dibayar) < 0 ? 0 : total - dibayar;
}

class AppState extends ChangeNotifier {
  String nama = 'Marna';
  String email = 'marnaarn@gmail.com';
  String password = '';
  bool registered = false;
  final List<Customer> pelanggan = [];
  final List<Paket> paket = defaultPaket();
  final List<Booking> booking = [];
  Paket? preselect; // paket yang dipilih dari halaman Paket untuk Booking
  Uint8List? foto; // foto profil

  void changed() => notifyListeners();

  void reset() {
    pelanggan.clear();
    paket
      ..clear()
      ..addAll(defaultPaket());
    booking.clear();
    preselect = null;
    foto = null;
    registered = false;
    password = '';
    notifyListeners();
  }
}

final app = AppState();

// ======================= HELPER =======================
String rp(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp $b';
}

String fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

int parseInt(String s) => int.tryParse(s.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

void toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

void goAuth(BuildContext c) => Navigator.of(c).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const AuthPage()), (r) => false);

InputDecoration fieldDeco(String hint, {Widget? suffix}) {
  OutlineInputBorder b(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c));
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: kMuted, fontSize: 14),
    filled: true,
    fillColor: Colors.white,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: b(kBorder),
    enabledBorder: b(kBorder),
    focusedBorder: b(kCrimson),
    suffixIcon: suffix,
  );
}

// ======================= MAIN =======================
void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final light = ThemeData.light().textTheme;
    TextStyle? f(TextStyle? s) =>
        s == null ? null : GoogleFonts.playfairDisplay(textStyle: s);
    final base = light
        .copyWith(
          displayLarge: f(light.displayLarge),
          displayMedium: f(light.displayMedium),
          displaySmall: f(light.displaySmall),
          headlineLarge: f(light.headlineLarge),
          headlineMedium: f(light.headlineMedium),
          headlineSmall: f(light.headlineSmall),
          titleLarge: f(light.titleLarge),
          titleMedium: f(light.titleMedium),
          titleSmall: f(light.titleSmall),
          bodyLarge: f(light.bodyLarge),
          bodyMedium: f(light.bodyMedium),
          bodySmall: f(light.bodySmall),
          labelLarge: f(light.labelLarge),
          labelMedium: f(light.labelMedium),
          labelSmall: f(light.labelSmall),
        )
        .apply(bodyColor: kPlum, displayColor: kPlum);
    return MaterialApp(
      title: 'Glowra',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kCrimson),
        textTheme: base,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const AuthPage(),
    );
  }
}

// ======================= WIDGET REUSABLE =======================
class GlowraLogo extends StatelessWidget {
  final double size;
  const GlowraLogo({super.key, this.size = 26});

  Widget fallback() {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: size + 6,
        height: size + 6,
        alignment: Alignment.center,
        decoration:
            const BoxDecoration(color: kCrimson, shape: BoxShape.circle),
        child: Text('G',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: size * 0.8)),
      ),
      const SizedBox(width: 8),
      Text('Glowra',
          style: TextStyle(
              color: kCrimson, fontWeight: FontWeight.w600, fontSize: size)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (kLogoWithText) {
      return Image.asset(kLogoPath,
          height: size * 1.8,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => fallback());
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Image.asset(kLogoPath,
          height: size * 1.4,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => fallback()),
      const SizedBox(width: 8),
      Text('Glowra',
          style: TextStyle(
              color: kCrimson, fontWeight: FontWeight.w600, fontSize: size)),
    ]);
  }
}

class UserAvatar extends StatelessWidget {
  final double radius;
  const UserAvatar({super.key, this.radius = 17});

  @override
  Widget build(BuildContext context) {
    final f = app.foto;
    if (f != null) {
      return CircleAvatar(
          radius: radius,
          backgroundColor: kHead,
          backgroundImage: MemoryImage(f));
    }
    return CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFFF3D3E6),
        child: Text(app.nama.isEmpty ? '?' : app.nama[0].toUpperCase(),
            style: TextStyle(
                color: kPlum,
                fontWeight: FontWeight.w600,
                fontSize: radius * 0.9)));
  }
}

class AppCard extends StatelessWidget {
  final String? title, subtitle;
  final Widget child;
  const AppCard({super.key, this.title, this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: kCard, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (title != null)
          Text(title!,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500)),
        if (subtitle != null)
          Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(subtitle!,
                  style: const TextStyle(color: kMuted, fontSize: 13))),
        if (title != null) const SizedBox(height: 14),
        child,
      ]),
    );
  }
}

class PageTitle extends StatelessWidget {
  final String title, subtitle;
  const PageTitle(this.title, this.subtitle, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w500)),
        Text(subtitle, style: const TextStyle(color: kMuted, fontSize: 16)),
      ]),
    );
  }
}

class LabeledField extends StatelessWidget {
  final String label, hint;
  final TextEditingController? controller;
  final int maxLines;
  final bool obscure, readOnly;
  final VoidCallback? onTap;
  final TextInputType? keyboard;
  const LabeledField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.maxLines = 1,
    this.obscure = false,
    this.readOnly = false,
    this.onTap,
    this.keyboard,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: kLabel),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          obscureText: obscure,
          readOnly: readOnly,
          onTap: onTap,
          keyboardType: keyboard,
          style: const TextStyle(fontSize: 14),
          decoration: fieldDeco(hint),
        ),
      ]),
    );
  }
}

class PinkDropdown<T> extends StatelessWidget {
  final String label, hint;
  final T? value;
  final List<T> items;
  final String Function(T) text;
  final ValueChanged<T?> onChanged;
  const PinkDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.text,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (label.isNotEmpty) Text(label, style: kLabel),
        if (label.isNotEmpty) const SizedBox(height: 6),
        InputDecorator(
          decoration: fieldDeco(''),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: items.contains(value) ? value : null,
              isExpanded: true,
              isDense: true,
              hint: Text(hint,
                  style: const TextStyle(color: kMuted, fontSize: 14)),
              items: [
                for (final i in items)
                  DropdownMenuItem<T>(
                      value: i,
                      child: Text(text(i),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14))),
              ],
              onChanged: onChanged,
            ),
          ),
        ),
      ]),
    );
  }
}

class PinkButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool filled;
  const PinkButton(this.text, this.onPressed, {super.key, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: filled ? kCrimson : kBtn,
        foregroundColor: filled ? Colors.white : kCrimson,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        side: filled
            ? null
            : const BorderSide(color: Color(0xFFB05080), width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(text,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String title, subtitle;
  const EmptyState(this.title, this.subtitle, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircleAvatar(
              radius: 14,
              backgroundColor: Colors.white,
              child: Text('0', style: TextStyle(fontSize: 13))),
          const SizedBox(height: 10),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 2),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kMuted, fontSize: 12)),
        ]),
      ),
    );
  }
}

class TwoCol extends StatelessWidget {
  final Widget left, right;
  final int leftFlex, rightFlex;
  const TwoCol(
      {super.key,
      required this.left,
      required this.right,
      this.leftFlex = 1,
      this.rightFlex = 1});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth >= 720) {
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: leftFlex, child: left),
          const SizedBox(width: 20),
          Expanded(flex: rightFlex, child: right),
        ]);
      }
      return Column(children: [left, const SizedBox(height: 16), right]);
    });
  }
}

class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double minItemWidth, gap;
  const ResponsiveGrid(
      {super.key,
      required this.children,
      this.minItemWidth = 200,
      this.gap = 12});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final cols =
          (box.maxWidth / minItemWidth).floor().clamp(1, children.length).toInt();
      final w = (box.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(spacing: gap, runSpacing: gap, children: [
        for (final ch in children) SizedBox(width: w, child: ch),
      ]);
    });
  }
}

class StatCard extends StatelessWidget {
  final String title, value;
  final String? sub;
  const StatCard(this.title, this.value, {super.key, this.sub});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kBorder)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text(value,
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: kCrimson)),
        if (sub != null) ...[
          const SizedBox(height: 4),
          Text(sub!, style: const TextStyle(fontSize: 12, color: kMuted)),
        ],
      ]),
    );
  }
}

class LineRow extends StatelessWidget {
  final String left, right;
  const LineRow(this.left, this.right, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
          color: kCard, borderRadius: BorderRadius.circular(14)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(left,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        Text(right, style: const TextStyle(color: kMuted, fontSize: 14)),
      ]),
    );
  }
}

Widget cell(String s) => Text(s,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(fontSize: 13));

class DataTableLite extends StatelessWidget {
  final List<String> headers;
  final List<int> flex;
  final List<List<Widget>> rows;
  final double minWidth;
  const DataTableLite(
      {super.key,
      required this.headers,
      required this.flex,
      required this.rows,
      this.minWidth = 560});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth < minWidth ? minWidth : c.maxWidth;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: w,
          child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                  color: kHead, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                for (int i = 0; i < headers.length; i++)
                  Expanded(
                      flex: flex[i],
                      child: Text(headers[i],
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13))),
              ]),
            ),
            for (final r in rows)
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: kHead))),
                child: Row(children: [
                  for (int i = 0; i < r.length; i++)
                    Expanded(
                        flex: flex[i],
                        child: Align(
                            alignment: Alignment.centerLeft, child: r[i])),
                ]),
              ),
          ]),
        ),
      );
    });
  }
}

// ======================= LOGIN / REGISTER =======================
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;
  final nama = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  final konf = TextEditingController();

  @override
  void dispose() {
    nama.dispose();
    email.dispose();
    pass.dispose();
    konf.dispose();
    super.dispose();
  }

  void submit() {
    final e = email.text.trim();
    if (isLogin) {
      if (e.isEmpty || pass.text.isEmpty) {
        toast(context, 'Email dan password wajib diisi');
        return;
      }
      app.email = e;
      if (!app.registered) {
        final prefix = e.split('@').first;
        if (prefix.isNotEmpty) {
          app.nama = prefix[0].toUpperCase() + prefix.substring(1);
        }
      }
      if (app.password.isEmpty) app.password = pass.text;
    } else {
      if (nama.text.trim().isEmpty || e.isEmpty || pass.text.isEmpty) {
        toast(context, 'Semua kolom wajib diisi');
        return;
      }
      if (!e.contains('@')) {
        toast(context, 'Format email tidak valid');
        return;
      }
      if (pass.text.length < 8) {
        toast(context, 'Password minimal 8 karakter');
        return;
      }
      if (pass.text != konf.text) {
        toast(context, 'Konfirmasi password tidak sama');
        return;
      }
      app.nama = nama.text.trim();
      app.email = e;
      app.password = pass.text;
      app.registered = true;
    }
    app.changed();
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
  }

  Widget hero() {
    Widget circle(double s) => Container(
        width: s,
        height: s,
        decoration: const BoxDecoration(
            color: Color(0x33FFFFFF), shape: BoxShape.circle));
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3F1030), Color(0xFFA0286F)]),
      ),
      child: Stack(children: [
        Positioned(top: -50, right: -30, child: circle(200)),
        Positioned(bottom: -70, left: -60, child: circle(260)),
        Positioned(top: 24, left: 24, child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: const GlowraLogo(size: 20),
        )),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('MAKEUP ARTIST & STUDIO',
                      style: TextStyle(
                          color: Color(0xFFFFD9A0),
                          letterSpacing: 1.2,
                          fontSize: 13)),
                  SizedBox(height: 14),
                  Text('Setiap Rias, tercatat rapi.',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          height: 1.2)),
                  SizedBox(height: 14),
                  Text(
                      'Kelola jadwal, klien, paket layanan, dan pembayaran dengan rapi, agar Anda fokus pada karya terbaik.',
                      style: TextStyle(
                          color: Colors.white, fontSize: 14, height: 1.5)),
                ]),
          ),
        ),
      ]),
    );
  }

  Widget tab(String text, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: active ? kCrimson : Colors.transparent,
              borderRadius: BorderRadius.circular(12)),
          child: Text(text,
              style: TextStyle(
                  color: active ? Colors.white : kPlum,
                  fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  Widget form() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const GlowraLogo(size: 22),
        const SizedBox(height: 10),
        const Text('Selamat Datang',
            style: TextStyle(
                fontSize: 30,
                color: Color(0xFF7A1B5E),
                fontWeight: FontWeight.w500)),
        Text(
            isLogin
                ? 'Masuk untuk mengelola studio Anda'
                : 'Daftar untuk mengelola studio Anda',
            style: const TextStyle(fontSize: 13)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
              color: kCard, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            tab('Masuk', isLogin, () => setState(() => isLogin = true)),
            tab('Daftar', !isLogin, () => setState(() => isLogin = false)),
          ]),
        ),
        const SizedBox(height: 18),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!isLogin)
            LabeledField(
                label: 'Nama Lengkap',
                hint: 'Masukkan nama lengkap',
                controller: nama),
          LabeledField(
              label: 'Email',
              hint: 'Masukkan email',
              controller: email,
              keyboard: TextInputType.emailAddress),
          LabeledField(
              label: 'Password',
              hint: isLogin ? '********' : 'Buat Password',
              controller: pass,
              obscure: true),
          if (!isLogin)
            LabeledField(
                label: 'Konfirmasi Password',
                hint: 'Ulangi password',
                controller: konf,
                obscure: true),
        ]),
        if (isLogin)
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () => toast(context, 'Fitur lupa password belum tersedia'),
              child: const Text('Lupa password?',
                  style: TextStyle(color: kCrimson, fontSize: 12)),
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
            width: double.infinity,
            child: PinkButton(isLogin ? 'Masuk' : 'Daftar', submit,
                filled: true)),
        if (!isLogin) ...[
          const SizedBox(height: 10),
          Wrap(alignment: WrapAlignment.center, children: [
            const Text('Sudah punya akun? '),
            GestureDetector(
              onTap: () => setState(() => isLogin = true),
              child: const Text('Login di sini',
                  style: TextStyle(color: kCrimson)),
            ),
          ]),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth >= 760;
        return Row(children: [
          if (wide) Expanded(flex: 4, child: hero()),
          Expanded(
            flex: 5,
            child: Container(
              color: const Color(0xFFFFF6F8),
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: form()),
                ),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}

// ======================= SHELL (NAVBAR / SIDEBAR) =======================
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  static const titles = [
    'Beranda', 'Pelanggan', 'Paket', 'Booking', 'Laporan',
    'Contact', 'About', 'Profil'
  ];
  static const icons = [
    Icons.home_outlined,
    Icons.people_outline,
    Icons.inventory_2_outlined,
    Icons.event_note_outlined,
    Icons.bar_chart_outlined,
    Icons.call_outlined,
    Icons.info_outline,
    Icons.person_outline,
  ];

  Widget page() {
    switch (index) {
      case 0:
        return DashboardPage(onGo: (i) => setState(() => index = i));
      case 1:
        return const PelangganPage();
      case 2:
        return PaketPage(onBook: (p) {
          app.preselect = p;
          setState(() => index = 3);
        });
      case 3:
        return const BookingPage();
      case 4:
        return const LaporanPage();
      case 5:
        return const ContactPage();
      case 6:
        return const AboutPage();
      default:
        return const ProfilPage();
    }
  }

  Widget navItem(int i, {bool closeDrawer = false}) {
    final active = i == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() => index = i);
          if (closeDrawer) Navigator.of(context).pop();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
              color: active ? const Color(0xFFF7DCEB) : Colors.transparent,
              borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            Icon(icons[i], size: 20, color: active ? kCrimson : kPlum),
            const SizedBox(width: 10),
            Text(titles[i],
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: active ? kCrimson : kPlum)),
          ]),
        ),
      ),
    );
  }

  // Menu utama di bar bawah (layar sempit); sisanya di "Lainnya"
  static const mainCount = 4;

  void showMore() {
    showModalBottomSheet(
      context: context,
      backgroundColor: kSide,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: kBorder, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            for (int i = mainCount; i < titles.length; i++)
              ListTile(
                leading: Icon(icons[i],
                    color: index == i ? kCrimson : kPlum),
                title: Text(titles[i],
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: index == i ? kCrimson : kPlum)),
                selected: index == i,
                selectedTileColor: const Color(0xFFF7DCEB),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => index = i);
                },
              ),
          ]),
        ),
      ),
    );
  }

  Widget bottomNav() {
    final sel = index < mainCount ? index : mainCount;
    return NavigationBar(
      backgroundColor: kSide,
      surfaceTintColor: kSide,
      indicatorColor: const Color(0xFFF7DCEB),
      selectedIndex: sel,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: (i) {
        if (i < mainCount) {
          setState(() => index = i);
        } else {
          showMore();
        }
      },
      destinations: [
        for (int i = 0; i < mainCount; i++)
          NavigationDestination(
              icon: Icon(icons[i], color: kPlum),
              selectedIcon: Icon(icons[i], color: kCrimson),
              label: titles[i]),
        const NavigationDestination(
            icon: Icon(Icons.more_horiz, color: kPlum),
            selectedIcon: Icon(Icons.more_horiz, color: kCrimson),
            label: 'Lainnya'),
      ],
    );
  }

  // Bar bawah dengan semua menu (layar lebar)
  Widget bottomNavAll() {
    return NavigationBar(
      backgroundColor: kSide,
      surfaceTintColor: kSide,
      indicatorColor: const Color(0xFFF7DCEB),
      selectedIndex: index,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: (i) => setState(() => index = i),
      destinations: [
        for (int i = 0; i < titles.length; i++)
          NavigationDestination(
              icon: Icon(icons[i], color: kPlum),
              selectedIcon: Icon(icons[i], color: kCrimson),
              label: titles[i]),
      ],
    );
  }

  Widget userChip() {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(app.nama, style: const TextStyle(fontSize: 16)),
      const SizedBox(width: 8),
      const UserAvatar(radius: 17),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        return LayoutBuilder(builder: (context, c) {
          if (c.maxWidth >= 860) {
            return Scaffold(
              bottomNavigationBar: kBottomNavAlways ? bottomNavAll() : null,
              body: Column(children: [
                Container(
                  height: 62,
                  decoration: const BoxDecoration(
                      color: kSide,
                      border: Border(bottom: BorderSide(color: kBorder))),
                  child: Row(children: [
                    const SizedBox(
                        width: 170, child: Center(child: GlowraLogo())),
                    const Spacer(),
                    userChip(),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => goAuth(context),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: kMuted,
                          side: const BorderSide(color: kBorder)),
                      child: const Text('Keluar'),
                    ),
                    const SizedBox(width: 20),
                  ]),
                ),
                Expanded(
                  child: Row(children: [
                    if (kShowSidebar || !kBottomNavAlways)
                      Container(
                        width: 170,
                        decoration: const BoxDecoration(
                            color: kSide,
                            border: Border(right: BorderSide(color: kBorder))),
                        child: ListView(
                            padding: const EdgeInsets.only(top: 14),
                            children: [
                              for (int i = 0; i < titles.length; i++)
                                navItem(i),
                            ]),
                      ),
                    Expanded(
                      child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24), child: page()),
                    ),
                  ]),
                ),
              ]),
            );
          }
          // layar sempit (HP): Drawer
          return Scaffold(
            appBar: AppBar(
              backgroundColor: kSide,
              surfaceTintColor: kSide,
              title: const GlowraLogo(size: 22),
              actions: [
                const UserAvatar(radius: 16),
                IconButton(
                    tooltip: 'Keluar',
                    icon: const Icon(Icons.logout),
                    onPressed: () => goAuth(context)),
              ],
            ),
            drawer: Drawer(
              backgroundColor: kSide,
              child: SafeArea(
                child: ListView(children: [
                  const Padding(
                      padding: EdgeInsets.all(18), child: GlowraLogo(size: 26)),
                  for (int i = 0; i < titles.length; i++)
                    navItem(i, closeDrawer: true),
                ]),
              ),
            ),
            body: SingleChildScrollView(
                padding: const EdgeInsets.all(16), child: page()),
            bottomNavigationBar: bottomNav(),
          );
        });
      },
    );
  }
}

// ======================= BERANDA =======================
class PromoCarousel extends StatefulWidget {
  const PromoCarousel({super.key});

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  final PageController _ctrl = PageController(viewportFraction: 0.94);
  Timer? _timer;
  int _cur = 0;

  final promos = const [
    ['Diskon Wedding 20%', 'Paket pengantin lengkap + hairdo', 0xFF3B1730, 0xFFB03A78],
    ['Paket Wisuda Hemat', 'Makeup natural mulai Rp150.000', 0xFFC21E56, 0xFFEE8AB0],
    ['Promo Akhir Tahun', 'Gratis touch-up untuk booking Desember', 0xFF7A1B5E, 0xFFD060A0],
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_ctrl.hasClients) return;
      _ctrl.animateToPage((_cur + 1) % promos.length,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      SizedBox(
        height: 140,
        child: PageView.builder(
          controller: _ctrl,
          itemCount: promos.length,
          onPageChanged: (i) => setState(() => _cur = i),
          itemBuilder: (context, i) {
            final p = promos[i];
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(p[2] as int), Color(p[3] as int)]),
              ),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p[0] as String,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(p[1] as String,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14)),
                  ]),
            );
          },
        ),
      ),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (int i = 0; i < promos.length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: _cur == i ? 20 : 8,
            height: 8,
            decoration: BoxDecoration(
                color: _cur == i ? kCrimson : kBorder,
                borderRadius: BorderRadius.circular(4)),
          ),
      ]),
    ]);
  }
}

class DashboardPage extends StatelessWidget {
  final void Function(int) onGo;
  const DashboardPage({super.key, required this.onGo});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final t0 = DateTime(now.year, now.month, now.day);
    final up = app.booking
        .where((b) => !b.tanggal.isBefore(t0) && b.statusBooking == 'Menunggu')
        .toList()
      ..sort((a, b) => a.tanggal.compareTo(b.tanggal));
    final pendapatan = app.booking.fold<int>(0, (s, b) => s + b.dibayar);
    final sisa = app.booking.fold<int>(0, (s, b) => s + b.sisa);
    final lunas = app.booking.where((b) => b.statusBayar == 'Lunas').length;
    final menunggu =
        app.booking.where((b) => b.statusBooking == 'Menunggu').length;
    final selesai =
        app.booking.where((b) => b.statusBooking == 'Selesai').length;
    final kosong = app.pelanggan.isEmpty && app.booking.isEmpty;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Halo, ${app.nama}',
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
      Text('Glowra Studio · Laporan ${kBulan[now.month - 1]}',
          style: const TextStyle(fontSize: 16)),
      const SizedBox(height: 16),
      const PromoCarousel(),
      const SizedBox(height: 16),
      if (kosong)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: kCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: kBorder)),
          child: Row(children: [
            const Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Selamat Datang di Glowra',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 2),
                    Text('Belum ada data di studio kamu.',
                        style: TextStyle(fontSize: 12, color: kMuted)),
                  ]),
            ),
            TextButton(
                onPressed: () => onGo(1), child: const Text('Mulai')),
          ]),
        ),
      if (kosong) const SizedBox(height: 16),
      ResponsiveGrid(minItemWidth: 200, children: [
        StatCard('Booking Terdekat',
            up.isEmpty ? 'Belum ada' : fmtDate(up.first.tanggal),
            sub: up.isEmpty
                ? 'Tidak ada jadwal'
                : '${up.first.pelanggan.nama} · ${up.first.jam}'),
        StatCard('Total Pendapatan', rp(pendapatan),
            sub: 'dari ${app.booking.length} transaksi'),
        StatCard('Sisa Pembayaran', rp(sisa),
            sub: sisa == 0 ? 'Tidak ada tagihan' : 'Masih ada tagihan'),
        StatCard('Transaksi Lunas', '$lunas',
            sub: 'dari ${app.booking.length} transaksi'),
      ]),
      const SizedBox(height: 18),
      TwoCol(
        left: AppCard(
          title: 'Status booking',
          subtitle: app.booking.isEmpty ? 'Belum ada booking' : null,
          child: Column(children: [
            Row(children: [
              Expanded(child: _pill('Menunggu', menunggu)),
              const SizedBox(width: 10),
              Expanded(child: _pill('Selesai', selesai)),
            ]),
            if (app.booking.isEmpty)
              const EmptyState(
                  'Status belum ada', 'Status booking akan muncul di sini'),
          ]),
        ),
        right: AppCard(
          title: 'Ringkasan data',
          subtitle: kosong ? 'Semua data masih kosong' : null,
          child: Column(children: [
            _sumRow('Total paket', app.paket.length),
            _sumRow('Total pelanggan', app.pelanggan.length),
            _sumRow('Total booking', app.booking.length),
          ]),
        ),
      ),
    ]);
  }

  Widget _pill(String t, int n) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Text('$t · $n', style: const TextStyle(fontSize: 14)),
      );

  Widget _sumRow(String t, int n) => Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: kBorder))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(t, style: const TextStyle(fontSize: 14)),
          Text('$n', style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
      );
}

// ======================= PELANGGAN =======================
class PelangganPage extends StatefulWidget {
  const PelangganPage({super.key});

  @override
  State<PelangganPage> createState() => _PelangganPageState();
}

class _PelangganPageState extends State<PelangganPage> {
  final nama = TextEditingController();
  final telp = TextEditingController();
  final email = TextEditingController();
  final alamat = TextEditingController();
  Customer? editing;

  @override
  void dispose() {
    nama.dispose();
    telp.dispose();
    email.dispose();
    alamat.dispose();
    super.dispose();
  }

  void clearForm() {
    nama.clear();
    telp.clear();
    email.clear();
    alamat.clear();
  }

  void mulaiEdit(Customer c) {
    setState(() {
      editing = c;
      nama.text = c.nama;
      telp.text = c.telp;
      email.text = c.email;
      alamat.text = c.alamat;
    });
  }

  void batalEdit() {
    setState(() {
      editing = null;
      clearForm();
    });
  }

  void simpan() {
    if (nama.text.trim().isEmpty) {
      toast(context, 'Nama pelanggan wajib diisi');
      return;
    }
    final e = editing;
    if (e != null) {
      e.nama = nama.text.trim();
      e.telp = telp.text.trim();
      e.email = email.text.trim();
      e.alamat = alamat.text.trim();
      setState(() => editing = null);
      toast(context, 'Perubahan pelanggan disimpan');
    } else {
      app.pelanggan.add(Customer(nama.text.trim(), telp.text.trim(),
          email.text.trim(), alamat.text.trim()));
      toast(context, 'Pelanggan disimpan');
    }
    clearForm();
    app.changed();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = editing != null;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const PageTitle('Pelanggan', 'Simpan data klien Anda.'),
      TwoCol(
        leftFlex: 4,
        rightFlex: 6,
        left: AppCard(
          title: isEdit ? 'Edit Pelanggan' : 'Tambah Pelanggan',
          subtitle: isEdit ? 'Ubah data lalu simpan perubahan' : null,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            LabeledField(
                label: 'Nama Pelanggan',
                hint: 'Masukkan nama',
                controller: nama),
            LabeledField(
                label: 'No. Telepon',
                hint: 'Contoh: 081234567890',
                controller: telp,
                keyboard: TextInputType.phone),
            LabeledField(
                label: 'Email',
                hint: 'nama@gmail.com',
                controller: email,
                keyboard: TextInputType.emailAddress),
            LabeledField(
                label: 'Alamat',
                hint: 'Masukkan alamat',
                controller: alamat,
                maxLines: 3),
            const SizedBox(height: 4),
            Wrap(spacing: 10, runSpacing: 10, children: [
              PinkButton(isEdit ? 'Simpan Perubahan' : 'Simpan Pelanggan', simpan),
              if (isEdit)
                OutlinedButton(
                  onPressed: batalEdit,
                  style: OutlinedButton.styleFrom(
                      foregroundColor: kMuted,
                      side: const BorderSide(color: kBorder),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  child: const Text('Batal'),
                ),
            ]),
          ]),
        ),
        right: AppCard(
          title: 'Daftar Pelanggan',
          child: app.pelanggan.isEmpty
              ? const EmptyState('Data pelanggan belum ada',
                  'Data pelanggan yang kamu masukkan muncul di sini')
              : DataTableLite(
                  headers: const ['Nama', 'No. Telepon', 'Email', 'Alamat', 'Aksi'],
                  flex: const [3, 3, 4, 4, 2],
                  rows: [
                    for (final c in app.pelanggan)
                      [
                        cell(c.nama),
                        cell(c.telp),
                        cell(c.email),
                        cell(c.alamat),
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          InkWell(
                            onTap: () => mulaiEdit(c),
                            child: const Tooltip(
                              message: 'Edit',
                              child: Icon(Icons.edit_outlined,
                                  size: 20, color: kPlum),
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: () {
                              if (editing == c) batalEdit();
                              app.booking.removeWhere((b) => b.pelanggan == c);
                              app.pelanggan.remove(c);
                              app.changed();
                            },
                            child: const Tooltip(
                              message: 'Hapus',
                              child: Icon(Icons.delete_outline,
                                  size: 20, color: kCrimson),
                            ),
                          ),
                        ]),
                      ],
                  ],
                ),
        ),
      ),
    ]);
  }
}

// ======================= PAKET =======================
class PaketPage extends StatelessWidget {
  final void Function(Paket) onBook;
  const PaketPage({super.key, required this.onBook});

  static IconData iconFor(String jenis) {
    switch (jenis) {
      case 'Wedding':
        return Icons.favorite_outline;
      case 'Graduation':
        return Icons.school_outlined;
      case 'Party':
        return Icons.celebration_outlined;
      case 'Prewedding':
        return Icons.camera_alt_outlined;
      case 'Engagement':
        return Icons.diamond_outlined;
      default:
        return Icons.face_retouching_natural;
    }
  }

  static const _grads = [
    [Color(0xFF3B1730), Color(0xFFB03A78)],
    [Color(0xFFC21E56), Color(0xFFEE8AB0)],
    [Color(0xFF7A1B5E), Color(0xFFD060A0)],
  ];

  Widget header(Paket p, int i, double height) {
    final g = _grads[i % _grads.length];
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: g)),
      child: Stack(children: [
        Center(child: Icon(iconFor(p.jenis), color: Colors.white70, size: 38)),
        Positioned(
          left: 12,
          top: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: Text(p.jenis,
                style: const TextStyle(
                    fontSize: 11,
                    color: kCrimson,
                    fontWeight: FontWeight.w600)),
          ),
        ),
      ]),
    );
  }

  void showDetail(BuildContext context, Paket p, int i) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              header(p, i, 120),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.nama,
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(p.deskripsi,
                          style: const TextStyle(
                              fontSize: 14, height: 1.5, color: kMuted)),
                      const SizedBox(height: 14),
                      Row(children: [
                        const Icon(Icons.schedule, size: 18, color: kCrimson),
                        const SizedBox(width: 6),
                        Text('Durasi ${p.durasi}'),
                      ]),
                      if (p.gambar.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(children: [
                          const Icon(Icons.image_outlined,
                              size: 18, color: kCrimson),
                          const SizedBox(width: 6),
                          Text(p.gambar,
                              style: const TextStyle(
                                  fontSize: 13, color: kMuted)),
                        ]),
                      ],
                      const SizedBox(height: 14),
                      Text(rp(p.harga),
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: kCrimson)),
                      const SizedBox(height: 18),
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Tutup')),
                        const SizedBox(width: 8),
                        PinkButton('Booking Paket Ini', () {
                          Navigator.pop(ctx);
                          onBook(p);
                        }, filled: true),
                      ]),
                    ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const PageTitle('Paket Layanan', 'Ketuk paket untuk melihat detail dan booking'),
      ResponsiveGrid(minItemWidth: 260, gap: 16, children: [
        for (int i = 0; i < app.paket.length; i++)
          Material(
            color: kCard,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => showDetail(context, app.paket[i], i),
              child: Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: kBorder)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      header(app.paket[i], i, 90),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(app.paket[i].nama,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(app.paket[i].deskripsi,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 12, color: kMuted)),
                              const SizedBox(height: 10),
                              Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(rp(app.paket[i].harga),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: kCrimson)),
                                    Row(children: [
                                      const Icon(Icons.schedule,
                                          size: 14, color: kMuted),
                                      const SizedBox(width: 4),
                                      Text(app.paket[i].durasi,
                                          style: const TextStyle(
                                              fontSize: 12, color: kMuted)),
                                    ]),
                                  ]),
                            ]),
                      ),
                    ]),
              ),
            ),
          ),
      ]),
    ]);
  }
}

// ======================= BOOKING =======================
class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  Customer? selCust;
  Paket? selPaket;
  DateTime? tgl;
  TimeOfDay? jam;
  String statusBooking = 'Menunggu';
  String? metode;
  String statusBayar = 'Belum Lunas';

  final tglCtrl = TextEditingController();
  final jamCtrl = TextEditingController();
  final lokasi = TextEditingController();
  final totalCtrl = TextEditingController();
  final dibayar = TextEditingController();
  final catatan = TextEditingController();

  @override
  void initState() {
    super.initState();
    final p = app.preselect;
    if (p != null) {
      selPaket = p;
      totalCtrl.text = rp(p.harga);
      app.preselect = null;
    }
  }

  @override
  void dispose() {
    tglCtrl.dispose();
    jamCtrl.dispose();
    lokasi.dispose();
    totalCtrl.dispose();
    dibayar.dispose();
    catatan.dispose();
    super.dispose();
  }

  String fmtJam(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> pickDate() async {
    final d = await showDatePicker(
        context: context,
        initialDate: tgl ?? DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime(2100));
    if (d != null) {
      setState(() {
        tgl = d;
        tglCtrl.text = fmtDate(d);
      });
    }
  }

  Future<void> pickTime() async {
    final t = await showTimePicker(
        context: context, initialTime: jam ?? TimeOfDay.now());
    if (t != null) {
      setState(() {
        jam = t;
        jamCtrl.text = fmtJam(t);
      });
    }
  }

  void simpan() {
    if (selCust == null || selPaket == null || tgl == null || jam == null) {
      toast(context, 'Pelanggan, paket, tanggal, dan jam wajib diisi');
      return;
    }
    final total = selPaket!.harga;
    final bayar =
        statusBayar == 'Lunas' ? total : parseInt(dibayar.text);
    app.booking.add(Booking(
      pelanggan: selCust!,
      paket: selPaket!,
      tanggal: tgl!,
      jam: fmtJam(jam!),
      lokasi: lokasi.text.trim(),
      metode: metode ?? '-',
      statusBayar: statusBayar,
      catatan: catatan.text.trim(),
      total: total,
      dibayar: bayar,
      statusBooking: statusBooking,
    ));
    setState(() {
      selCust = null;
      selPaket = null;
      tgl = null;
      jam = null;
      metode = null;
      statusBooking = 'Menunggu';
      statusBayar = 'Belum Lunas';
      tglCtrl.clear();
      jamCtrl.clear();
      lokasi.clear();
      totalCtrl.clear();
      dibayar.clear();
      catatan.clear();
    });
    app.changed();
    toast(context, 'Booking disimpan');
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const PageTitle('Booking', 'Jadwal dan pembayaran di form yang tertera'),
      TwoCol(
        left: AppCard(
          title: '1. Jadwal',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PinkDropdown<Customer>(
              label: 'Pelanggan',
              hint: '--Pilih Pelanggan--',
              value: selCust,
              items: app.pelanggan,
              text: (c) => c.nama,
              onChanged: (v) => setState(() => selCust = v),
            ),
            PinkDropdown<Paket>(
              label: 'Paket MUA',
              hint: '--Pilih Paket--',
              value: selPaket,
              items: app.paket,
              text: (p) => '${p.nama} (${rp(p.harga)})',
              onChanged: (v) => setState(() {
                selPaket = v;
                totalCtrl.text = v == null ? '' : rp(v.harga);
              }),
            ),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: LabeledField(
                      label: 'Tanggal',
                      hint: 'dd/mm/yyyy',
                      controller: tglCtrl,
                      readOnly: true,
                      onTap: pickDate)),
              const SizedBox(width: 12),
              Expanded(
                  child: LabeledField(
                      label: 'Jam',
                      hint: '--:--',
                      controller: jamCtrl,
                      readOnly: true,
                      onTap: pickTime)),
            ]),
            LabeledField(
                label: 'Lokasi',
                hint: 'Contoh: Hotel, rumah, gedung',
                controller: lokasi),
            PinkDropdown<String>(
              label: 'Status Booking',
              hint: 'Menunggu',
              value: statusBooking,
              items: const ['Menunggu', 'Selesai'],
              text: (s) => s,
              onChanged: (v) => setState(() => statusBooking = v ?? 'Menunggu'),
            ),
          ]),
        ),
        right: AppCard(
          title: '2. Pembayaran',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            LabeledField(
                label: 'Total (otomatis dari paket)',
                hint: 'Rp. 0',
                controller: totalCtrl,
                readOnly: true),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: LabeledField(
                      label: 'Dibayar',
                      hint: 'Rp. 0',
                      controller: dibayar,
                      keyboard: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(
                child: PinkDropdown<String>(
                  label: 'Metode',
                  hint: '--Pilih--',
                  value: metode,
                  items: const ['Tunai', 'Transfer', 'QRIS'],
                  text: (s) => s,
                  onChanged: (v) => setState(() => metode = v),
                ),
              ),
            ]),
            PinkDropdown<String>(
              label: 'Status Bayar',
              hint: 'Belum lunas / Lunas',
              value: statusBayar,
              items: const ['Belum Lunas', 'DP', 'Lunas'],
              text: (s) => s,
              onChanged: (v) => setState(() => statusBayar = v ?? 'Belum Lunas'),
            ),
            LabeledField(
                label: 'Catatan',
                hint: 'Tambahkan catatan jika perlu',
                controller: catatan),
            const SizedBox(height: 4),
            PinkButton('Simpan Booking', simpan),
          ]),
        ),
      ),
      const SizedBox(height: 20),
      AppCard(
        title: 'Daftar Booking',
        child: app.booking.isEmpty
            ? const EmptyState('Belum ada booking',
                'Booking yang kamu simpan akan tampil di sini')
            : DataTableLite(
                minWidth: 640,
                headers: const [
                  'Pelanggan', 'Paket', 'Tanggal', 'Jam', 'Catatan', 'Status', 'Aksi'
                ],
                flex: const [3, 3, 3, 2, 3, 3, 1],
                rows: [
                  for (final b in app.booking)
                    [
                      cell(b.pelanggan.nama),
                      cell(b.paket.nama),
                      cell(fmtDate(b.tanggal)),
                      cell(b.jam),
                      cell(b.catatan),
                      InkWell(
                        onTap: () {
                          b.statusBooking = b.statusBooking == 'Menunggu'
                              ? 'Selesai'
                              : 'Menunggu';
                          app.changed();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                              color: b.statusBooking == 'Selesai'
                                  ? const Color(0xFFB7F0B1)
                                  : const Color(0xFFFFE3A8),
                              borderRadius: BorderRadius.circular(10)),
                          child: Text(b.statusBooking,
                              style: const TextStyle(fontSize: 12)),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          app.booking.remove(b);
                          app.changed();
                        },
                        child: const Icon(Icons.delete_outline,
                            size: 20, color: kCrimson),
                      ),
                    ],
                ],
              ),
      ),
    ]);
  }
}

// ======================= LAPORAN =======================
class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key});

  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  String periode = 'Semua';
  String statusF = 'Semua';

  List<Booking> get filtered {
    final mi = periode == 'Semua' ? 0 : kBulan.indexOf(periode) + 1;
    return app.booking
        .where((b) =>
            (mi == 0 || b.tanggal.month == mi) &&
            (statusF == 'Semua' || b.statusBayar == statusF))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final data = filtered;
    final pendapatan = data.fold<int>(0, (s, b) => s + b.dibayar);
    final sisa = data.fold<int>(0, (s, b) => s + b.sisa);
    final nilai = data.fold<int>(0, (s, b) => s + b.total);
    int cnt(String s) => data.where((b) => b.statusBayar == s).length;
    int cntB(String s) => data.where((b) => b.statusBooking == s).length;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const PageTitle(
          'Laporan', 'Ringkasan seluruh transaksi dan pembayaran studio kamu'),
      Wrap(spacing: 12, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.end, children: [
        SizedBox(
          width: 160,
          child: PinkDropdown<String>(
            label: 'Periode',
            hint: '--Bulan--',
            value: periode,
            items: ['Semua', ...kBulan],
            text: (s) => s,
            onChanged: (v) => setState(() => periode = v ?? 'Semua'),
          ),
        ),
        SizedBox(
          width: 160,
          child: PinkDropdown<String>(
            label: 'Status Bayar',
            hint: '--Semua--',
            value: statusF,
            items: const ['Semua', 'DP', 'Lunas', 'Belum Lunas'],
            text: (s) => s,
            onChanged: (v) => setState(() => statusF = v ?? 'Semua'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: PinkButton('Cetak',
              () => toast(context, 'Fitur cetak belum tersedia')),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: PinkButton('Unduh PDF',
              () => toast(context, 'Fitur unduh PDF belum tersedia'),
              filled: true),
        ),
      ]),
      const SizedBox(height: 8),
      ResponsiveGrid(minItemWidth: 200, children: [
        StatCard('Total Transaksi', '${data.length}'),
        StatCard('Total Pendapatan', rp(pendapatan)),
        StatCard('Sisa Pembayaran', rp(sisa)),
        StatCard('Nilai Transaksi', rp(nilai)),
      ]),
      const SizedBox(height: 12),
      ResponsiveGrid(minItemWidth: 240, children: [
        LineRow('DP', '${cnt('DP')} Transaksi'),
        LineRow('Lunas', '${cnt('Lunas')} Transaksi'),
        LineRow('Belum Lunas', '${cnt('Belum Lunas')} Transaksi'),
      ]),
      const SizedBox(height: 12),
      ResponsiveGrid(minItemWidth: 300, children: [
        LineRow('Booking Menunggu', '${cntB('Menunggu')}'),
        LineRow('Booking Selesai', '${cntB('Selesai')}'),
      ]),
      const SizedBox(height: 18),
      AppCard(
        title: 'Detail Laporan Transaksi',
        subtitle: 'Daftar transaksi beserta status pembayaran dan pengerjaan makeup',
        child: data.isEmpty
            ? const EmptyState('Laporan Masih Kosong',
                'Laporan akan terisi setelah ada booking dan transaksi')
            : DataTableLite(
                minWidth: 820,
                headers: const [
                  'Pelanggan', 'Paket', 'Tanggal', 'Total', 'Dibayar', 'Sisa',
                  'Metode', 'Status Bayar', 'Status Booking'
                ],
                flex: const [3, 3, 3, 3, 3, 3, 2, 3, 3],
                rows: [
                  for (final b in data)
                    [
                      cell(b.pelanggan.nama),
                      cell(b.paket.nama),
                      cell(fmtDate(b.tanggal)),
                      cell(rp(b.total)),
                      cell(rp(b.dibayar)),
                      cell(rp(b.sisa)),
                      cell(b.metode),
                      cell(b.statusBayar),
                      cell(b.statusBooking),
                    ],
                ],
              ),
      ),
    ]);
  }
}

// ======================= PROFIL =======================
class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  late final TextEditingController nama = TextEditingController(text: app.nama);
  late final TextEditingController email =
      TextEditingController(text: app.email);
  final passNow = TextEditingController();
  final passNew = TextEditingController();
  final passKonf = TextEditingController();

  @override
  void dispose() {
    nama.dispose();
    email.dispose();
    passNow.dispose();
    passNew.dispose();
    passKonf.dispose();
    super.dispose();
  }

  Future<void> pilihFoto() async {
    try {
      final x = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 600,
          maxHeight: 600,
          imageQuality: 85);
      if (x == null) return;
      final bytes = await x.readAsBytes();
      app.foto = bytes;
      app.changed();
      if (mounted) toast(context, 'Foto profil diperbarui');
    } catch (e) {
      if (mounted) toast(context, 'Gagal memilih foto');
    }
  }

  void hapusFoto() {
    app.foto = null;
    app.changed();
    toast(context, 'Foto profil dihapus');
  }

  void simpanProfil() {
    if (nama.text.trim().isEmpty || !email.text.contains('@')) {
      toast(context, 'Nama dan email harus valid');
      return;
    }
    app.nama = nama.text.trim();
    app.email = email.text.trim();
    app.changed();
    toast(context, 'Profil diperbarui');
  }

  void updatePassword() {
    if (passNow.text != app.password) {
      toast(context, 'Password saat ini salah');
      return;
    }
    if (passNew.text.length < 8) {
      toast(context, 'Password baru minimal 8 karakter');
      return;
    }
    if (passNew.text != passKonf.text) {
      toast(context, 'Konfirmasi password tidak sama');
      return;
    }
    app.password = passNew.text;
    passNow.clear();
    passNew.clear();
    passKonf.clear();
    toast(context, 'Password diperbarui');
  }

  Future<void> hapusAkun() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus akun?'),
        content: const Text(
            'Akun dan seluruh datanya akan dihapus permanen dan tidak dapat dikembalikan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true && mounted) {
      app.reset();
      goAuth(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF3A1530), Color(0xFFD0608E)]),
        ),
        child: Row(children: [
          GestureDetector(
            onTap: pilihFoto,
            child: Stack(children: [
              Container(
                width: 70,
                height: 70,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    image: app.foto != null
                        ? DecorationImage(
                            image: MemoryImage(app.foto!), fit: BoxFit.cover)
                        : null),
                child: app.foto == null
                    ? Padding(
                        padding: const EdgeInsets.all(8),
                        child: Image.asset(kLogoPath,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Text('G',
                                style: TextStyle(
                                    color: kCrimson,
                                    fontSize: 34,
                                    fontWeight: FontWeight.bold))))
                    : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(
                      color: kCrimson, shape: BoxShape.circle),
                  child: const Icon(Icons.camera_alt,
                      size: 12, color: Colors.white),
                ),
              ),
            ]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(app.nama,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w500)),
                  Text(app.email,
                      style: const TextStyle(color: Colors.white, fontSize: 15)),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                        color: const Color(0xFFB7F0B1),
                        borderRadius: BorderRadius.circular(8)),
                    child: const Text('Akun Aktif',
                        style: TextStyle(fontSize: 12, color: Color(0xFF14501A))),
                  ),
                ]),
          ),
        ]),
      ),
      const SizedBox(height: 20),
      TwoCol(
        left: AppCard(
          title: 'Informasi Profil',
          subtitle: 'Ubah foto, nama, dan alamat email',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(children: [
                const UserAvatar(radius: 32),
                const SizedBox(width: 14),
                Expanded(
                  child: Wrap(spacing: 8, runSpacing: 6, children: [
                    PinkButton(app.foto == null ? 'Pilih Foto' : 'Ganti Foto',
                        pilihFoto),
                    if (app.foto != null)
                      TextButton(
                          onPressed: hapusFoto,
                          child: const Text('Hapus Foto',
                              style: TextStyle(color: kCrimson))),
                  ]),
                ),
              ]),
            ),
            LabeledField(label: 'Nama', hint: 'Nama', controller: nama),
            LabeledField(
                label: 'Email',
                hint: 'email@gmail.com',
                controller: email,
                keyboard: TextInputType.emailAddress),
            PinkButton('Simpan Perubahan', simpanProfil),
          ]),
        ),
        right: AppCard(
          title: 'Keamanan Akun',
          subtitle: 'Perbarui password akun',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            LabeledField(
                label: 'Password saat ini',
                hint: '********',
                controller: passNow,
                obscure: true),
            LabeledField(
                label: 'Password baru',
                hint: 'Minimal 8 karakter',
                controller: passNew,
                obscure: true),
            LabeledField(
                label: 'Konfirmasi Password',
                hint: 'Ulangi Password baru',
                controller: passKonf,
                obscure: true),
            PinkButton('Perbarui Password', updatePassword),
          ]),
        ),
      ),
      const SizedBox(height: 20),
      AppCard(
        title: 'Pengaturan Akun',
        subtitle:
            'Akun dan seluruh datanya akan dihapus permanen dan tidak dapat dikembalikan.',
        child: OutlinedButton(
          onPressed: hapusAkun,
          style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFE53935),
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFFE53935)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          child: const Text('Hapus Akun'),
        ),
      ),
    ]);
  }
}


// ======================= CONTACT =======================
class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  Widget tile(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kBorder)),
      child: Row(children: [
        CircleAvatar(
            backgroundColor: kHead,
            child: Icon(icon, color: kCrimson, size: 20)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(color: kMuted, fontSize: 14)),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nama = TextEditingController();
    final email = TextEditingController();
    final pesan = TextEditingController();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const PageTitle('Contact', 'Hubungi Glowra Studio kapan saja'),
      TwoCol(
        leftFlex: 4,
        rightFlex: 5,
        left: AppCard(
          title: 'Informasi Kontak',
          child: Column(children: [
            tile(Icons.phone, 'Telepon / WhatsApp', '+62 831-3830-9827'),
            tile(Icons.email, 'Email', 'glowra.studio@gmail.com'),
            tile(Icons.camera_alt, 'Instagram', '@glowra.studio'),
            tile(Icons.location_on, 'Alamat', 'Majene, Sulawesi Barat'),
            tile(Icons.schedule, 'Jam Operasional',
                'Senin - Sabtu, 08.00 - 20.00 WITA'),
          ]),
        ),
        right: AppCard(
          title: 'Kirim Pesan',
          subtitle: 'Kami akan membalas secepatnya',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            LabeledField(
                label: 'Nama', hint: 'Masukkan nama', controller: nama),
            LabeledField(
                label: 'Email',
                hint: 'nama@gmail.com',
                controller: email,
                keyboard: TextInputType.emailAddress),
            LabeledField(
                label: 'Pesan',
                hint: 'Tulis pesan Anda',
                controller: pesan,
                maxLines: 4),
            PinkButton('Kirim Pesan', () {
              if (nama.text.trim().isEmpty || pesan.text.trim().isEmpty) {
                toast(context, 'Nama dan pesan wajib diisi');
                return;
              }
              nama.clear();
              email.clear();
              pesan.clear();
              toast(context, 'Pesan terkirim. Terima kasih!');
            }),
          ]),
        ),
      ),
    ]);
  }
}

// ======================= ABOUT =======================
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const fitur = [
    [Icons.people_outline, 'Data Pelanggan', 'Simpan data klien dengan rapi.'],
    [Icons.inventory_2_outlined, 'Paket Layanan', 'Atur paket makeup dan harga.'],
    [Icons.event_note_outlined, 'Booking', 'Kelola jadwal dan pembayaran.'],
    [Icons.bar_chart_outlined, 'Laporan', 'Pantau pendapatan studio Anda.'],
  ];

  static const tim = ['St. Rahma', 'Kristia'];

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const PageTitle('About', 'Mengenal Glowra lebih dekat'),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF3A1530), Color(0xFFD0608E)]),
        ),
        child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Setiap Rias, tercatat rapi.',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                  'Glowra adalah aplikasi pencatatan untuk makeup artist dan studio. Kelola jadwal, klien, paket layanan, dan pembayaran dalam satu tempat, agar Anda fokus pada karya terbaik.',
                  style: TextStyle(
                      color: Colors.white, fontSize: 14, height: 1.5)),
            ]),
      ),
      const SizedBox(height: 18),
      ResponsiveGrid(minItemWidth: 220, children: [
        for (final f in fitur)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: kCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kBorder)),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(f[0] as IconData, color: kCrimson),
                  const SizedBox(height: 8),
                  Text(f[1] as String,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(f[2] as String,
                      style: const TextStyle(color: kMuted, fontSize: 13)),
                ]),
          ),
      ]),
      const SizedBox(height: 18),
      AppCard(
        title: 'OWNER',
        subtitle: 'MARNA',
        child: ResponsiveGrid(minItemWidth: 200, children: [
          for (final m in tim)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kBorder)),
              child: Row(children: [
                const CircleAvatar(
                    backgroundColor: kHead,
                    child: Icon(Icons.person, color: kCrimson)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold)),
                        const Text('MUA',
                            style: TextStyle(color: kMuted, fontSize: 12)),
                      ]),
                ),
              ]),
            ),
        ]),
      ),
    ]);
  }
}