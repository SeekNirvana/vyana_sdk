# Third-Party Notices

Vyana SDK is maintained by Seek Nirvana for apps that support PRANA and SVARA rings.

## Seek Nirvana

Vyana SDK

Copyright (c) 2026 SeekNirvana

Seek Nirvana licenses this SDK distribution under the GNU Lesser General Public License v3.0. See `LICENSE` and `LICENSE-GPL-3.0.txt`.

When distributing an app that includes this SDK, keep the required SDK notices and license copies with your distribution and provide source for SDK changes as required by LGPL-3.0.

## Yucheng-Originated SDK Code

This SDK includes code and related files originally made available through the Yucheng Flutter SDK under the Mulan Permissive Software License, Version 2.

The English Mulan PSL v2 license text is preserved in `LICENSE-MULANPSL-2.0.txt`.

Keep upstream copyright, patent, trademark, and disclaimer notices intact when redistributing this SDK or an app that includes it.

## Native Vendor Artifacts

This SDK includes Android AAR/JAR/SO artifacts and iOS vendored frameworks copied from the working SDK package used by the Vyana app. These artifacts are preserved as supplied and are not fully auditable from source in this repository.

The native artifacts are inventoried in `docs/NATIVE_ARTIFACTS.md`.

Before removing, replacing, or redistributing native artifacts outside the PRANA app use case, complete a separate legal and security review.

## SVARA Ring Library

SVARA support includes the compiled JY Ring SDK: `jy-ring-android-0.3.1.aar` for Android and `JyBleSdk.xcframework` 1.0.7 for iOS, in `packages/vyana_svara`. It is included as supplied by its vendor, and its source is not in this repository.

It is not covered by this repository's LGPL-3.0 or Mulan PSL v2 licenses. Its own terms:

- Copyright holder: _to be completed by Seek Nirvana's legal team_
- License or agreement, and redistribution terms: _to be completed by Seek Nirvana's legal team_

According to its vendor, the library contains these open-source components: WebRTC and WebRTC Audio Processing, Abseil, Ooura FFT, SPL sqrt floor, WebRTC FFT, PFFFT, RNNoise and Opus. Their license texts, and the WebRTC patent notice, are in `packages/vyana_svara/third_party_licenses`. Keep them with any copy of the library, including apps that contain it.

## Trademark Notice

Seek Nirvana, Vyana, PRANA, SVARA, Yucheng, YCBT, JieLi, Realtek, Nordic, and other names may be trademarks of their respective owners. This package does not grant trademark rights except as required for license notice and attribution.
