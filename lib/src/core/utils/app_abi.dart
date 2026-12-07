/// Android's per-ABI `versionCode` scheme, as produced by
/// `flutter build apk --split-per-abi`: `raw = offset + base`, where the offset
/// is 1000 (armeabi-v7a), 2000 (arm64-v8a), 3000 (x86), 4000 (x86_64) and 0
/// for a build that is not split (Play Store bundle, debug).
///
/// The update server compares only the base code and picks the APK for the
/// installed ABI, so the client reports both separately.
const _abiByOffset = {
  0: 'universal',
  1: 'armeabi-v7a',
  2: 'arm64-v8a',
  3: 'x86',
  4: 'x86_64',
};

/// The release's own version code, without the ABI offset (`2029` -> `29`).
int baseVersionCode(int rawVersionCode) => rawVersionCode % 1000;

/// The ABI this build was made for, from the offset in [rawVersionCode].
/// `universal` when there is no offset or it is not one the server knows.
String installedAbi(int rawVersionCode) =>
    _abiByOffset[rawVersionCode ~/ 1000] ?? 'universal';
