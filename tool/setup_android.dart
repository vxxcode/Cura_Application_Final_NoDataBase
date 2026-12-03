// Run once from the project root:   dart run tool/setup_android.dart
// Patches the generated Android project for notifications and safer defaults.
import 'dart:io';

void main() {
  final root = Directory.current.path;
  var changed = false;

  // ---------------------------------------------------------------- gradle
  final kts = File('$root/android/app/build.gradle.kts');
  final groovy = File('$root/android/app/build.gradle');
  if (kts.existsSync()) {
    var s = kts.readAsStringSync();
    if (!s.contains('isCoreLibraryDesugaringEnabled')) {
      s = s.replaceFirstMapped(RegExp(r'compileOptions\s*\{'),
          (m) => '${m[0]}\n        isCoreLibraryDesugaringEnabled = true');
      changed = true;
    }
    if (!s.contains('desugar_jdk_libs')) {
      const dep =
          '    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")';
      if (RegExp(r'^dependencies\s*\{', multiLine: true).hasMatch(s)) {
        s = s.replaceFirstMapped(RegExp(r'^dependencies\s*\{', multiLine: true),
            (m) => '${m[0]}\n$dep');
      } else {
        s = '$s\ndependencies {\n$dep\n}\n';
      }
      changed = true;
    }
    kts.writeAsStringSync(s);
    stdout.writeln('Patched android/app/build.gradle.kts');
  } else if (groovy.existsSync()) {
    var s = groovy.readAsStringSync();
    if (!s.contains('coreLibraryDesugaringEnabled')) {
      s = s.replaceFirstMapped(RegExp(r'compileOptions\s*\{'),
          (m) => '${m[0]}\n        coreLibraryDesugaringEnabled true');
      changed = true;
    }
    if (!s.contains('desugar_jdk_libs')) {
      const dep =
          "    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'";
      if (RegExp(r'^dependencies\s*\{', multiLine: true).hasMatch(s)) {
        s = s.replaceFirstMapped(RegExp(r'^dependencies\s*\{', multiLine: true),
            (m) => '${m[0]}\n$dep');
      } else {
        s = "$s\ndependencies {\n$dep\n}\n";
      }
      changed = true;
    }
    groovy.writeAsStringSync(s);
    stdout.writeln('Patched android/app/build.gradle');
  } else {
    stderr.writeln('android/app/build.gradle(.kts) not found. '
        'Run "flutter create --project-name cura ." first.');
    exit(1);
  }

  // -------------------------------------------------------------- manifest
  final mf = File('$root/android/app/src/main/AndroidManifest.xml');
  if (mf.existsSync()) {
    var s = mf.readAsStringSync();
    if (!s.contains('POST_NOTIFICATIONS')) {
      s = s.replaceFirst('<application',
          '<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>\n    <application');
      changed = true;
    }
    if (!s.contains('android:allowBackup')) {
      s = s.replaceFirst('<application', '<application android:allowBackup="false"');
      changed = true;
    }
    s = s.replaceFirst('android:label="cura"', 'android:label="Cura"');
    mf.writeAsStringSync(s);
    stdout.writeln('Patched AndroidManifest.xml');
  } else {
    stderr.writeln('AndroidManifest.xml not found.');
    exit(1);
  }

  stdout.writeln(changed
      ? 'Done. Now run: flutter pub get && flutter build apk --release'
      : 'Already set up. Nothing to change.');
}
