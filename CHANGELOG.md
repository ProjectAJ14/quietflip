# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## 2026-12-12

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`auth` - `v0.1.3+4`](#auth---v0134)
 - [`cloud_sync` - `v0.1.3+4`](#cloud_sync---v0134)
 - [`device_services` - `v0.1.3+4`](#device_services---v0134)
 - [`flip_clock` - `v0.1.3+4`](#flip_clock---v0134)
 - [`live_activity` - `v0.1.3+4`](#live_activity---v0134)
 - [`localization` - `v0.1.3+4`](#localization---v0134)
 - [`quietflip` - `v0.1.3+4`](#quietflip---v0134)

Packages versioned in lockstep only:

> Packages listed below have no changes of their own. Their versions have been bumped to keep all packages in this workspace in lockstep.

 - `analytics` - `v0.1.3+4`
 - `core` - `v0.1.3+4`
 - `crashlytics` - `v0.1.3+4`
 - `dashboard` - `v0.1.3+4`
 - `design_system` - `v0.1.3+4`
 - `developer` - `v0.1.3+4`
 - `di` - `v0.1.3+4`
 - `feature_flags` - `v0.1.3+4`
 - `network` - `v0.1.3+4`
 - `notifications` - `v0.1.3+4`
 - `timekeeping` - `v0.1.3+4`
 - `utils` - `v0.1.3+4`

---

#### `auth` - `v0.1.3+4`

 - **FIX**(auth): offer Apple sign-in on macOS and let users leave sign-in. ([60bc5b02](https://github.com/ProjectAJ14/quietflip/commit/60bc5b02d33b70bc3b4c8cbf339396b3ca89e4f0))

#### `cloud_sync` - `v0.1.3+4`

 - **FEAT**(flip_clock): apply settings to all devices faster, safe against clock skew. ([5dfddc81](https://github.com/ProjectAJ14/quietflip/commit/5dfddc81fa83a3b5c95a73c7d33d078128e437d4))

#### `device_services` - `v0.1.3+4`

 - **FEAT**: show a running timer or stopwatch outside the app. ([158179a8](https://github.com/ProjectAJ14/quietflip/commit/158179a8fcfcd5885413fa065282496a6a4088cd))

#### `flip_clock` - `v0.1.3+4`

 - **FEAT**: show a running timer or stopwatch outside the app. ([158179a8](https://github.com/ProjectAJ14/quietflip/commit/158179a8fcfcd5885413fa065282496a6a4088cd))
 - **FEAT**(flip_clock): apply settings to all devices faster, safe against clock skew. ([5dfddc81](https://github.com/ProjectAJ14/quietflip/commit/5dfddc81fa83a3b5c95a73c7d33d078128e437d4))

#### `live_activity` - `v0.1.3+4`

 - **FEAT**: show a running timer or stopwatch outside the app. ([158179a8](https://github.com/ProjectAJ14/quietflip/commit/158179a8fcfcd5885413fa065282496a6a4088cd))

#### `localization` - `v0.1.3+4`

 - **FEAT**(flip_clock): apply settings to all devices faster, safe against clock skew. ([5dfddc81](https://github.com/ProjectAJ14/quietflip/commit/5dfddc81fa83a3b5c95a73c7d33d078128e437d4))

#### `quietflip` - `v0.1.3+4`

 - **FIX**(auth): offer Apple sign-in on macOS and let users leave sign-in. ([60bc5b02](https://github.com/ProjectAJ14/quietflip/commit/60bc5b02d33b70bc3b4c8cbf339396b3ca89e4f0))
 - **FIX**(android): add release OAuth clients to google-services.json. ([9b7e6701](https://github.com/ProjectAJ14/quietflip/commit/9b7e67019548edfa43708addd1906e8ceebd8b3b))
 - **FEAT**: show a running timer or stopwatch outside the app. ([158179a8](https://github.com/ProjectAJ14/quietflip/commit/158179a8fcfcd5885413fa065282496a6a4088cd))
 - **DOCS**(store): record App Review notes for Apple's 2.1 information request. ([fabe6762](https://github.com/ProjectAJ14/quietflip/commit/fabe6762074384e29bfae4189a98c11b9d5a879a))


## 2026-12-05

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`quietflip` - `v0.1.2+3`](#quietflip---v0123)

Packages versioned in lockstep only:

> Packages listed below have no changes of their own. Their versions have been bumped to keep all packages in this workspace in lockstep.

 - `analytics` - `v0.1.2+3`
 - `auth` - `v0.1.2+3`
 - `cloud_sync` - `v0.1.2+3`
 - `core` - `v0.1.2+3`
 - `crashlytics` - `v0.1.2+3`
 - `dashboard` - `v0.1.2+3`
 - `design_system` - `v0.1.2+3`
 - `developer` - `v0.1.2+3`
 - `device_services` - `v0.1.2+3`
 - `di` - `v0.1.2+3`
 - `feature_flags` - `v0.1.2+3`
 - `flip_clock` - `v0.1.2+3`
 - `localization` - `v0.1.2+3`
 - `network` - `v0.1.2+3`
 - `notifications` - `v0.1.2+3`
 - `timekeeping` - `v0.1.2+3`
 - `utils` - `v0.1.2+3`

---

#### `quietflip` - `v0.1.2+3`

 - **FIX**(android): drop USE_EXACT_ALARM, request SCHEDULE_EXACT_ALARM on all versions. ([e62b9bb8](https://github.com/ProjectAJ14/quietflip/commit/e62b9bb8d019f38fcd073a9f99f492813b0271c3))
 - **DOCS**(store): record the 13 Google Play listing translations. ([dbe2bfb8](https://github.com/ProjectAJ14/quietflip/commit/dbe2bfb8c5aa8eae99fd91db3edd6622efc22e3b))
 - **DOCS**(store): record the App Store listing and its 13 translations. ([07ea24cb](https://github.com/ProjectAJ14/quietflip/commit/07ea24cbf266eaa17b5f1dfc6a348b1056d1f429))


## 2026-12-05

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`analytics` - `v0.1.1+2`](#analytics---v0112)
 - [`auth` - `v0.1.1+2`](#auth---v0112)
 - [`cloud_sync` - `v0.1.1+2`](#cloud_sync---v0112)
 - [`core` - `v0.1.1+2`](#core---v0112)
 - [`crashlytics` - `v0.1.1+2`](#crashlytics---v0112)
 - [`dashboard` - `v0.1.1+2`](#dashboard---v0112)
 - [`design_system` - `v0.1.1+2`](#design_system---v0112)
 - [`developer` - `v0.1.1+2`](#developer---v0112)
 - [`device_services` - `v0.1.1+2`](#device_services---v0112)
 - [`di` - `v0.1.1+2`](#di---v0112)
 - [`feature_flags` - `v0.1.1+2`](#feature_flags---v0112)
 - [`flip_clock` - `v0.1.1+2`](#flip_clock---v0112)
 - [`localization` - `v0.1.1+2`](#localization---v0112)
 - [`network` - `v0.1.1+2`](#network---v0112)
 - [`notifications` - `v0.1.1+2`](#notifications---v0112)
 - [`quietflip` - `v0.1.1+2`](#quietflip---v0112)
 - [`timekeeping` - `v0.1.1+2`](#timekeeping---v0112)
 - [`utils` - `v0.1.1+2`](#utils---v0112)

---

#### `analytics` - `v0.1.1+2`

 - **FEAT**(analytics): full usage analytics, drop the no-tracking promise. ([3de95e87](https://github.com/ProjectAJ14/quietflip/commit/3de95e876c795bf1565892c5613005a42997a5b7))
 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `auth` - `v0.1.1+2`

 - **REFACTOR**: every tap is a Pressable, enforced by a press gate. ([6bc173d1](https://github.com/ProjectAJ14/quietflip/commit/6bc173d1e0dedc68bce02660284fee82391b53f7))
 - **FIX**(auth): keep the app icon on wide sign-in screens. ([6da32487](https://github.com/ProjectAJ14/quietflip/commit/6da32487ad2bbd7c415644ef2c550540264e6c3b))
 - **FIX**(auth): show the app icon on the sign-in header. ([3d3f9e2e](https://github.com/ProjectAJ14/quietflip/commit/3d3f9e2ed402ffe6a52ce9329ccaa044a7680750))
 - **FEAT**: add optional sign-in and the Settings account page. ([c33f5e67](https://github.com/ProjectAJ14/quietflip/commit/c33f5e6740579543c6916035caf0cd6f17ac7f48))
 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `cloud_sync` - `v0.1.1+2`

 - **FEAT**: add optional sign-in and the Settings account page. ([c33f5e67](https://github.com/ProjectAJ14/quietflip/commit/c33f5e6740579543c6916035caf0cd6f17ac7f48))
 - **FEAT**(cloud_sync): add offline-first sync of user documents. ([1f7012ac](https://github.com/ProjectAJ14/quietflip/commit/1f7012acd3f4d142650c1f7889967fdd846eb3ac))

#### `core` - `v0.1.1+2`

 - **FEAT**(privacy): hosted privacy policy page linked from Settings. ([5e5dbe4e](https://github.com/ProjectAJ14/quietflip/commit/5e5dbe4e3cb56ff3ac1c0e0f7c7c6ae4ad558348))
 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `crashlytics` - `v0.1.1+2`

 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `dashboard` - `v0.1.1+2`

 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `design_system` - `v0.1.1+2`

 - **REFACTOR**: every tap is a Pressable, enforced by a press gate. ([6bc173d1](https://github.com/ProjectAJ14/quietflip/commit/6bc173d1e0dedc68bce02660284fee82391b53f7))
 - **PERF**(design_system): load the Arabic font only when the app is in Arabic. ([e2484a13](https://github.com/ProjectAJ14/quietflip/commit/e2484a139c75c1952c76e35607529457d5c4e51f))
 - **FIX**(flip_clock): flip toward the viewer, without the bounce. ([e65761bb](https://github.com/ProjectAJ14/quietflip/commit/e65761bb2894522bfde21965dc81d8e2444ea7bc))
 - **FIX**(flip_clock): centre digits on the split line in every face. ([253cc356](https://github.com/ProjectAJ14/quietflip/commit/253cc356e31b769dc62fc39f645b6f848f9eaad9))
 - **FIX**(design_system): iOS swipe back from a settings category. ([ffad821b](https://github.com/ProjectAJ14/quietflip/commit/ffad821bf1474566f6e2f9c465ba53d5d388fef7))
 - **FIX**(design_system): settings row labels get the rest of the row. ([e676ef5e](https://github.com/ProjectAJ14/quietflip/commit/e676ef5e1d3ac8ebf9134d26a7b653b76c4c95c4))
 - **FIX**(settings): reach both side edges in landscape. ([b33dd6d9](https://github.com/ProjectAJ14/quietflip/commit/b33dd6d9b9348cb0bf956bcbb59d3aa999ee25b5))
 - **FIX**(clock): change mode in place, without the title HUD. ([998f52c3](https://github.com/ProjectAJ14/quietflip/commit/998f52c37c8135e1db6f7b8f4d73840ed333b870))
 - **FIX**: close review gaps in chrome, layout, gallery and the corner gate. ([40a3cbef](https://github.com/ProjectAJ14/quietflip/commit/40a3cbef3c7190ce13ad02f67c83bd73446477ac))
 - **FIX**: island shrinks to a dot before it fades, breathes and floats. ([a317ecc6](https://github.com/ProjectAJ14/quietflip/commit/a317ecc6534860e4ab650d3a7204081f5c0575ce))
 - **FIX**: close review gaps in the island, presets and settings. ([3e59649a](https://github.com/ProjectAJ14/quietflip/commit/3e59649abe1ef8360dcf9516d84f0c9b724626a6))
 - **FIX**: two-row island uses radius-lg so corners never clip. ([c6c9846f](https://github.com/ProjectAJ14/quietflip/commit/c6c9846fdddd3df2f0dc855f79c210f442eab6e0))
 - **FIX**: first round of app feedback. ([831566a3](https://github.com/ProjectAJ14/quietflip/commit/831566a32b4795aa4a8ba5aed787cccc0898a5b2))
 - **FEAT**(design_system): mirror for right-to-left and bundle an Arabic fallback. ([c18466d5](https://github.com/ProjectAJ14/quietflip/commit/c18466d5944166a8704895c420b5e7850979aa1f))
 - **FEAT**(l10n): ship 13 languages and follow the device language. ([dcb8f87b](https://github.com/ProjectAJ14/quietflip/commit/dcb8f87b18c9536c64db15e6b8f93be9256f5dac))
 - **FEAT**(l10n): follow the device language (work in progress). ([6b040985](https://github.com/ProjectAJ14/quietflip/commit/6b040985c43d54af16db5a31454abc8fa2cbdb3a))
 - **FEAT**(design_system): give the island more depth. ([d6465e0c](https://github.com/ProjectAJ14/quietflip/commit/d6465e0c4e6d7034aa79b5c8137068a4a133a013))
 - **FEAT**(settings): platform shortcuts with animated gesture glyphs. ([fd046c09](https://github.com/ProjectAJ14/quietflip/commit/fd046c09e938e6d63667291efbe51f4a96bf5602))
 - **FEAT**(design_system): Pressable, AppButton and a no-ink theme. ([71bcf25c](https://github.com/ProjectAJ14/quietflip/commit/71bcf25cf061a5d6af9f315f10976702fb648ca5))
 - **FEAT**(design_system): pin a category to the bottom of SettingsShell. ([27c3211d](https://github.com/ProjectAJ14/quietflip/commit/27c3211d8784048be8e9de40958ba7e5735d751b))
 - **FEAT**(flip_clock): Sound & alerts picker with live wave tiles. ([d65898ff](https://github.com/ProjectAJ14/quietflip/commit/d65898ffe63965fe9f55aeb0ab2f17c20a3f85f3))
 - **FEAT**: Skins, Settings and Rotation back in the screen corners. ([a9ac7fd6](https://github.com/ProjectAJ14/quietflip/commit/a9ac7fd6465ecfe5c8ac7ec628bf013e69624255))
 - **FEAT**: one corner setting drives every shape in the app. ([3fa7e6f0](https://github.com/ProjectAJ14/quietflip/commit/3fa7e6f0b9078484f543094172910207c1017c44))
 - **FEAT**: timers settings and appearance skins strip. ([32502e14](https://github.com/ProjectAJ14/quietflip/commit/32502e143063990b03cddde253dff9e4f50dbb8f))
 - **FEAT**: island action tray replaces on-screen controls. ([7c039592](https://github.com/ProjectAJ14/quietflip/commit/7c0395929aa3f1d95fbd791b6f5ff23aa5919fd0))
 - **FEAT**: adaptive settings shell and categorised settings. ([c11a88f1](https://github.com/ProjectAJ14/quietflip/commit/c11a88f1a28a0a27619066e8fea9988e122b5640))
 - **FEAT**: island and corner-button chrome with idle collapse. ([6ed9b1c2](https://github.com/ProjectAJ14/quietflip/commit/6ed9b1c28198ea9f37887675ff69b18c73ef775c))
 - **FEAT**(design_system): mono theme, Geist and bundled digit faces. ([b90997db](https://github.com/ProjectAJ14/quietflip/commit/b90997db8f187ec91dd9dc1d5077b7da2bb80582))
 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `developer` - `v0.1.1+2`

 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `device_services` - `v0.1.1+2`

 - **FIX**(device_services): hide the orientation lock on iPad. ([93034beb](https://github.com/ProjectAJ14/quietflip/commit/93034beb934d82fbd2bbb30217805c1a4d3ae3fe))
 - **FIX**(audio): play sound previews on their own player. ([60f8f613](https://github.com/ProjectAJ14/quietflip/commit/60f8f613ef8ecdef8d1114fccf11de47b754c109))
 - **FIX**(sound): pool tick sounds and pick from current settings. ([a5fdcbd4](https://github.com/ProjectAJ14/quietflip/commit/a5fdcbd4d1e4944d9e29285fbf41c9e425a7a060))
 - **FEAT**(privacy): hosted privacy policy page linked from Settings. ([5e5dbe4e](https://github.com/ProjectAJ14/quietflip/commit/5e5dbe4e3cb56ff3ac1c0e0f7c7c6ae4ad558348))
 - **FEAT**(device_services): five tick and five alarm sounds. ([c3b34248](https://github.com/ProjectAJ14/quietflip/commit/c3b3424858a28e18f5928fe796bb7a6737fa2b5f))
 - **FEAT**: gestures, brightness and swipeable mode panels. ([de488f90](https://github.com/ProjectAJ14/quietflip/commit/de488f90c9a51dc7d90dc32bce169ca1b91727dd))
 - **FEAT**: orientation lock setting for phones and tablets. ([6cda3f46](https://github.com/ProjectAJ14/quietflip/commit/6cda3f46e819e1d512e690b55abaa24d8afde67e))
 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `di` - `v0.1.1+2`

 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `feature_flags` - `v0.1.1+2`

 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `flip_clock` - `v0.1.1+2`

 - **REFACTOR**: every tap is a Pressable, enforced by a press gate. ([6bc173d1](https://github.com/ProjectAJ14/quietflip/commit/6bc173d1e0dedc68bce02660284fee82391b53f7))
 - **FIX**: rebase countdown alerts on clock set back; no overflow on tiny windows. ([bc7b4988](https://github.com/ProjectAJ14/quietflip/commit/bc7b49882eb2f57e1df2183f035a710ce78badef))
 - **FIX**(analytics): count only user actions, report clean values and screens. ([c0e2cbff](https://github.com/ProjectAJ14/quietflip/commit/c0e2cbffb1f796641c5c6815eed7e7eb68440912))
 - **FIX**(device_services): hide the orientation lock on iPad. ([93034beb](https://github.com/ProjectAJ14/quietflip/commit/93034beb934d82fbd2bbb30217805c1a4d3ae3fe))
 - **FIX**(timer): serialize countdown saves, alerts and sounds. ([84346333](https://github.com/ProjectAJ14/quietflip/commit/8434633382d8dc83285bb1c4589828de07b2c796))
 - **FIX**(timer): preserve elapsed progress across backward clock corrections. ([e1816451](https://github.com/ProjectAJ14/quietflip/commit/e181645158cb6e5ae9d75af5f439b7e90718e88f))
 - **FIX**(flip_clock): settings rows build on the current state. ([2b3a204e](https://github.com/ProjectAJ14/quietflip/commit/2b3a204e1b8f91c51cca1d7f2948cfd05415e125))
 - **FIX**(flip_clock): centre digits on the split line in every face. ([253cc356](https://github.com/ProjectAJ14/quietflip/commit/253cc356e31b769dc62fc39f645b6f848f9eaad9))
 - **FIX**(audio): play sound previews on their own player. ([60f8f613](https://github.com/ProjectAJ14/quietflip/commit/60f8f613ef8ecdef8d1114fccf11de47b754c109))
 - **FIX**(flip_clock): flip toward the viewer, without the bounce. ([e65761bb](https://github.com/ProjectAJ14/quietflip/commit/e65761bb2894522bfde21965dc81d8e2444ea7bc))
 - **FIX**(settings): reach both side edges in landscape. ([b33dd6d9](https://github.com/ProjectAJ14/quietflip/commit/b33dd6d9b9348cb0bf956bcbb59d3aa999ee25b5))
 - **FIX**(clock): change mode in place, without the title HUD. ([998f52c3](https://github.com/ProjectAJ14/quietflip/commit/998f52c37c8135e1db6f7b8f4d73840ed333b870))
 - **FIX**(sound): pool tick sounds and pick from current settings. ([a5fdcbd4](https://github.com/ProjectAJ14/quietflip/commit/a5fdcbd4d1e4944d9e29285fbf41c9e425a7a060))
 - **FIX**: close review gaps in chrome, layout, gallery and the corner gate. ([40a3cbef](https://github.com/ProjectAJ14/quietflip/commit/40a3cbef3c7190ce13ad02f67c83bd73446477ac))
 - **FIX**: gallery tiles show the date only for skins that show it. ([f8df7745](https://github.com/ProjectAJ14/quietflip/commit/f8df7745a5b308595df01592f1706e5f8bf67c79))
 - **FIX**: gallery tiles show seconds only for skins that show them. ([36a878b9](https://github.com/ProjectAJ14/quietflip/commit/36a878b98b0755fa027d6dbfbc116a13155c5c7a))
 - **FIX**: close review gaps in the island, presets and settings. ([3e59649a](https://github.com/ProjectAJ14/quietflip/commit/3e59649abe1ef8360dcf9516d84f0c9b724626a6))
 - **FIX**: brightness HUD release, legible run controls, click toggles chrome. ([61b1f880](https://github.com/ProjectAJ14/quietflip/commit/61b1f8806d59ab7ea902739518821b136018a1f0))
 - **FIX**: first round of app feedback. ([831566a3](https://github.com/ProjectAJ14/quietflip/commit/831566a32b4795aa4a8ba5aed787cccc0898a5b2))
 - **FEAT**(flip_clock): sync settings through CloudSync. ([03b02170](https://github.com/ProjectAJ14/quietflip/commit/03b021706ca891a1c662576579997d0d8d971504))
 - **FEAT**(flip_clock): hinge pins, always-on split line, shaded flip. ([a8419fe9](https://github.com/ProjectAJ14/quietflip/commit/a8419fe9f9eb59880d728205dbe9056a49ad61e7))
 - **FEAT**(flip_clock): default Mono skin shows seconds cards and the date. ([a9583814](https://github.com/ProjectAJ14/quietflip/commit/a95838143b9c795cf262c3fb492b6cee9b7c8c29))
 - **FEAT**(settings): platform shortcuts with animated gesture glyphs. ([fd046c09](https://github.com/ProjectAJ14/quietflip/commit/fd046c09e938e6d63667291efbe51f4a96bf5602))
 - **FEAT**(skins): "In use" first in the gallery; Classic seconds. ([23d0fda0](https://github.com/ProjectAJ14/quietflip/commit/23d0fda08b6a80661d35b2f3099d4d90773f073c))
 - **FEAT**(settings): Theme and Orientation lead Appearance; strip starts with the selection. ([3f85e1fd](https://github.com/ProjectAJ14/quietflip/commit/3f85e1fde5cca815db9accc4a6daffd4e05d7129))
 - **FEAT**(clock): fill the screen and centre the clock. ([04df1729](https://github.com/ProjectAJ14/quietflip/commit/04df1729874a7e0321a344bf44818c36a12d7c56))
 - **FEAT**: seconds button, S shortcut and one-time seconds hint. ([ce70437c](https://github.com/ProjectAJ14/quietflip/commit/ce70437c576523939e9165dcd1a158b14073a2b5))
 - **FEAT**(design_system): Pressable, AppButton and a no-ink theme. ([71bcf25c](https://github.com/ProjectAJ14/quietflip/commit/71bcf25cf061a5d6af9f315f10976702fb648ca5))
 - **FEAT**(flip_clock): right-to-left layout with left-to-right time. ([7e9c0803](https://github.com/ProjectAJ14/quietflip/commit/7e9c0803bb10915f5cc27d3f4766a7c88949553d))
 - **FEAT**(analytics): full usage analytics, drop the no-tracking promise. ([3de95e87](https://github.com/ProjectAJ14/quietflip/commit/3de95e876c795bf1565892c5613005a42997a5b7))
 - **FEAT**(flip_clock): flip like a real split-flap. ([eee78297](https://github.com/ProjectAJ14/quietflip/commit/eee782973d234c69743d6fbcad3efc81c1d8373f))
 - **FEAT**: add optional sign-in and the Settings account page. ([c33f5e67](https://github.com/ProjectAJ14/quietflip/commit/c33f5e6740579543c6916035caf0cd6f17ac7f48))
 - **FEAT**: Skins, Settings and Rotation back in the screen corners. ([a9ac7fd6](https://github.com/ProjectAJ14/quietflip/commit/a9ac7fd6465ecfe5c8ac7ec628bf013e69624255))
 - **FEAT**(flip_clock): Sound & alerts picker with live wave tiles. ([d65898ff](https://github.com/ProjectAJ14/quietflip/commit/d65898ffe63965fe9f55aeb0ab2f17c20a3f85f3))
 - **FEAT**(flip_clock): SoundWave, a live wave per sound. ([8d0530ac](https://github.com/ProjectAJ14/quietflip/commit/8d0530acf1f40f7953358ed5af9131c1fc53b5b2))
 - **FEAT**(flip_clock): pick the tick and alarm sound in settings. ([cd8de721](https://github.com/ProjectAJ14/quietflip/commit/cd8de721d17f9d7b5160f23fc5ea4de97eef2045))
 - **FEAT**(device_services): five tick and five alarm sounds. ([c3b34248](https://github.com/ProjectAJ14/quietflip/commit/c3b3424858a28e18f5928fe796bb7a6737fa2b5f))
 - **FEAT**(flip_clock): paint the card and pins like the icon. ([0d7b030a](https://github.com/ProjectAJ14/quietflip/commit/0d7b030a6a5546aff58c41d6d4d181356c6763ad))
 - **FEAT**(flip_clock): cut hinges into the card as on the icon. ([bfd5efa1](https://github.com/ProjectAJ14/quietflip/commit/bfd5efa1f47212ae8c74ea2747b26ad3342a808f))
 - **FEAT**(store): render store screenshots from flutter test. ([e9221f5e](https://github.com/ProjectAJ14/quietflip/commit/e9221f5e060d173ee9633df9776d24fe037b5c79))
 - **FEAT**: gallery tiles show real settings; Customize on the selected tile. ([c16dee33](https://github.com/ProjectAJ14/quietflip/commit/c16dee330c41bd4f3411c3e932f1172c132f8df5))
 - **FEAT**: stopwatch laps in a grid that uses the width. ([6e8f174e](https://github.com/ProjectAJ14/quietflip/commit/6e8f174ecc9ffe36de9faa958a584fbc1af01b75))
 - **FEAT**: stack the clock on tall screens; date above the time. ([048818bd](https://github.com/ProjectAJ14/quietflip/commit/048818bd07cd0f1ce00e6cfbf259fede0acf9af7))
 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))
 - **FEAT**: one corner setting drives every shape in the app. ([3fa7e6f0](https://github.com/ProjectAJ14/quietflip/commit/3fa7e6f0b9078484f543094172910207c1017c44))
 - **FEAT**(l10n): ship 13 languages and follow the device language. ([dcb8f87b](https://github.com/ProjectAJ14/quietflip/commit/dcb8f87b18c9536c64db15e6b8f93be9256f5dac))
 - **FEAT**: two-digit hour card in 12-hour time. ([2caaed2c](https://github.com/ProjectAJ14/quietflip/commit/2caaed2ccdabdf6accfafc91b243b5da770f559d))
 - **FEAT**: timers settings and appearance skins strip. ([32502e14](https://github.com/ProjectAJ14/quietflip/commit/32502e143063990b03cddde253dff9e4f50dbb8f))
 - **FEAT**: stopwatch laps. ([2ef13d4e](https://github.com/ProjectAJ14/quietflip/commit/2ef13d4e93e9ddd8b5e0909181f2e18b57eb8eac))
 - **FEAT**: island action tray replaces on-screen controls. ([7c039592](https://github.com/ProjectAJ14/quietflip/commit/7c0395929aa3f1d95fbd791b6f5ff23aa5919fd0))
 - **FEAT**: merge Timer into Pomodoro with timer presets. ([4f529ef2](https://github.com/ProjectAJ14/quietflip/commit/4f529ef21b52eee0391839bc4c41643ec240f16c))
 - **FEAT**(privacy): hosted privacy policy page linked from Settings. ([5e5dbe4e](https://github.com/ProjectAJ14/quietflip/commit/5e5dbe4e3cb56ff3ac1c0e0f7c7c6ae4ad558348))
 - **FEAT**(l10n): follow the device language (work in progress). ([6b040985](https://github.com/ProjectAJ14/quietflip/commit/6b040985c43d54af16db5a31454abc8fa2cbdb3a))
 - **FEAT**: adaptive settings shell and categorised settings. ([c11a88f1](https://github.com/ProjectAJ14/quietflip/commit/c11a88f1a28a0a27619066e8fea9988e122b5640))
 - **FEAT**: night dimming for the flip clock digits. ([4b401745](https://github.com/ProjectAJ14/quietflip/commit/4b40174596e9d2a1d0bc2b4c16a79a69109c2ff4))
 - **FEAT**: island and corner-button chrome with idle collapse. ([6ed9b1c2](https://github.com/ProjectAJ14/quietflip/commit/6ed9b1c28198ea9f37887675ff69b18c73ef775c))
 - **FEAT**(flip_clock): skins, skin picker and customizer. ([ded955d7](https://github.com/ProjectAJ14/quietflip/commit/ded955d73de7f3ea15fa14c0f2df3a88863494c8))
 - **FEAT**: pomodoro preset on the timer. ([55f135ff](https://github.com/ProjectAJ14/quietflip/commit/55f135ff583034143c0f513a36809790139cea86))
 - **FEAT**: orientation lock setting for phones and tablets. ([6cda3f46](https://github.com/ProjectAJ14/quietflip/commit/6cda3f46e819e1d512e690b55abaa24d8afde67e))
 - **FEAT**: optional date line under the flip clock. ([afac62d0](https://github.com/ProjectAJ14/quietflip/commit/afac62d0914aa6c7ec898c9bf03323d4a644fa44))
 - **FEAT**(flip_clock): launch with the chrome hidden. ([2daac2a0](https://github.com/ProjectAJ14/quietflip/commit/2daac2a055ed89faca788f745a5351fd4c71a2cd))
 - **FEAT**: explain in plain words what full screen does. ([6212ca1d](https://github.com/ProjectAJ14/quietflip/commit/6212ca1dbfb94fbd9a509bbf4e17a30c241ef3ad))
 - **FEAT**: optional subtle movement against burn-in in full screen. ([0964af6b](https://github.com/ProjectAJ14/quietflip/commit/0964af6b7ece88adff657d5fa5f51d37a08ee333))
 - **FEAT**: gestures, brightness and swipeable mode panels. ([de488f90](https://github.com/ProjectAJ14/quietflip/commit/de488f90c9a51dc7d90dc32bce169ca1b91727dd))
 - **DOCS**(flip_clock): wrap the screen's doc comment at 80 columns. ([898701f9](https://github.com/ProjectAJ14/quietflip/commit/898701f9b945c80958eb48fa96334904e6e9fadd))
 - **DOCS**(flip_clock): describe the icon-true card geometry, paint and flip. ([069b7614](https://github.com/ProjectAJ14/quietflip/commit/069b7614af275bec9351c67a64c6d7f5f6b423bf))

#### `localization` - `v0.1.1+2`

 - **FIX**: close review gaps in the island, presets and settings. ([3e59649a](https://github.com/ProjectAJ14/quietflip/commit/3e59649abe1ef8360dcf9516d84f0c9b724626a6))
 - **FIX**: first round of app feedback. ([831566a3](https://github.com/ProjectAJ14/quietflip/commit/831566a32b4795aa4a8ba5aed787cccc0898a5b2))
 - **FEAT**(analytics): full usage analytics, drop the no-tracking promise. ([3de95e87](https://github.com/ProjectAJ14/quietflip/commit/3de95e876c795bf1565892c5613005a42997a5b7))
 - **FEAT**(l10n): ship Arabic. ([982f25d5](https://github.com/ProjectAJ14/quietflip/commit/982f25d51e252cdbeeba65f8ecbe7d21a08bb16d))
 - **FEAT**(l10n): ship 13 languages and follow the device language. ([dcb8f87b](https://github.com/ProjectAJ14/quietflip/commit/dcb8f87b18c9536c64db15e6b8f93be9256f5dac))
 - **FEAT**(l10n): follow the device language (work in progress). ([6b040985](https://github.com/ProjectAJ14/quietflip/commit/6b040985c43d54af16db5a31454abc8fa2cbdb3a))
 - **FEAT**(flip_clock): hinge pins, always-on split line, shaded flip. ([a8419fe9](https://github.com/ProjectAJ14/quietflip/commit/a8419fe9f9eb59880d728205dbe9056a49ad61e7))
 - **FEAT**(settings): platform shortcuts with animated gesture glyphs. ([fd046c09](https://github.com/ProjectAJ14/quietflip/commit/fd046c09e938e6d63667291efbe51f4a96bf5602))
 - **FEAT**(skins): "In use" first in the gallery; Classic seconds. ([23d0fda0](https://github.com/ProjectAJ14/quietflip/commit/23d0fda08b6a80661d35b2f3099d4d90773f073c))
 - **FEAT**: add optional sign-in and the Settings account page. ([c33f5e67](https://github.com/ProjectAJ14/quietflip/commit/c33f5e6740579543c6916035caf0cd6f17ac7f48))
 - **FEAT**(flip_clock): Sound & alerts picker with live wave tiles. ([d65898ff](https://github.com/ProjectAJ14/quietflip/commit/d65898ffe63965fe9f55aeb0ab2f17c20a3f85f3))
 - **FEAT**: gallery tiles show real settings; Customize on the selected tile. ([c16dee33](https://github.com/ProjectAJ14/quietflip/commit/c16dee330c41bd4f3411c3e932f1172c132f8df5))
 - **FEAT**: Skins, Settings and Rotation back in the screen corners. ([a9ac7fd6](https://github.com/ProjectAJ14/quietflip/commit/a9ac7fd6465ecfe5c8ac7ec628bf013e69624255))
 - **FEAT**: one corner setting drives every shape in the app. ([3fa7e6f0](https://github.com/ProjectAJ14/quietflip/commit/3fa7e6f0b9078484f543094172910207c1017c44))
 - **FEAT**: timers settings and appearance skins strip. ([32502e14](https://github.com/ProjectAJ14/quietflip/commit/32502e143063990b03cddde253dff9e4f50dbb8f))
 - **FEAT**: stopwatch laps. ([2ef13d4e](https://github.com/ProjectAJ14/quietflip/commit/2ef13d4e93e9ddd8b5e0909181f2e18b57eb8eac))
 - **FEAT**: island action tray replaces on-screen controls. ([7c039592](https://github.com/ProjectAJ14/quietflip/commit/7c0395929aa3f1d95fbd791b6f5ff23aa5919fd0))
 - **FEAT**: merge Timer into Pomodoro with timer presets. ([4f529ef2](https://github.com/ProjectAJ14/quietflip/commit/4f529ef21b52eee0391839bc4c41643ec240f16c))
 - **FEAT**: adaptive settings shell and categorised settings. ([c11a88f1](https://github.com/ProjectAJ14/quietflip/commit/c11a88f1a28a0a27619066e8fea9988e122b5640))
 - **FEAT**: gestures, brightness and swipeable mode panels. ([de488f90](https://github.com/ProjectAJ14/quietflip/commit/de488f90c9a51dc7d90dc32bce169ca1b91727dd))
 - **FEAT**: island and corner-button chrome with idle collapse. ([6ed9b1c2](https://github.com/ProjectAJ14/quietflip/commit/6ed9b1c28198ea9f37887675ff69b18c73ef775c))
 - **FEAT**(flip_clock): skins, skin picker and customizer. ([ded955d7](https://github.com/ProjectAJ14/quietflip/commit/ded955d73de7f3ea15fa14c0f2df3a88863494c8))
 - **FEAT**: pomodoro preset on the timer. ([55f135ff](https://github.com/ProjectAJ14/quietflip/commit/55f135ff583034143c0f513a36809790139cea86))
 - **FEAT**: orientation lock setting for phones and tablets. ([6cda3f46](https://github.com/ProjectAJ14/quietflip/commit/6cda3f46e819e1d512e690b55abaa24d8afde67e))
 - **FEAT**: optional date line under the flip clock. ([afac62d0](https://github.com/ProjectAJ14/quietflip/commit/afac62d0914aa6c7ec898c9bf03323d4a644fa44))
 - **FEAT**: explain in plain words what full screen does. ([6212ca1d](https://github.com/ProjectAJ14/quietflip/commit/6212ca1dbfb94fbd9a509bbf4e17a30c241ef3ad))
 - **FEAT**: optional subtle movement against burn-in in full screen. ([0964af6b](https://github.com/ProjectAJ14/quietflip/commit/0964af6b7ece88adff657d5fa5f51d37a08ee333))
 - **FEAT**: night dimming for the flip clock digits. ([4b401745](https://github.com/ProjectAJ14/quietflip/commit/4b40174596e9d2a1d0bc2b4c16a79a69109c2ff4))
 - **FEAT**: seconds button, S shortcut and one-time seconds hint. ([ce70437c](https://github.com/ProjectAJ14/quietflip/commit/ce70437c576523939e9165dcd1a158b14073a2b5))
 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `network` - `v0.1.1+2`

 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `notifications` - `v0.1.1+2`

 - **FIX**(notifications): stop asking for notification permission at launch. ([d0352141](https://github.com/ProjectAJ14/quietflip/commit/d035214148dcdd9892413411f2d124525968ec1e))
 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `quietflip` - `v0.1.1+2`

 - **REFACTOR**: every tap is a Pressable, enforced by a press gate. ([6bc173d1](https://github.com/ProjectAJ14/quietflip/commit/6bc173d1e0dedc68bce02660284fee82391b53f7))
 - **PERF**(design_system): load the Arabic font only when the app is in Arabic. ([e2484a13](https://github.com/ProjectAJ14/quietflip/commit/e2484a139c75c1952c76e35607529457d5c4e51f))
 - **FIX**(release): push the tag melos creates instead of rebuilding its name. ([f934d4b6](https://github.com/ProjectAJ14/quietflip/commit/f934d4b6f724bf3dce8ddb50c6c8f01d9c9b4095))
 - **FIX**(release): tag versions without a build suffix. ([f68f8192](https://github.com/ProjectAJ14/quietflip/commit/f68f8192e6258e60b5a8d9aea3691b26bd5f2733))
 - **FIX**(android): sign release builds with an upload key. ([54767664](https://github.com/ProjectAJ14/quietflip/commit/54767664924764393de35f55fa3a535fda20fc96))
 - **FIX**(analytics): count only user actions, report clean values and screens. ([c0e2cbff](https://github.com/ProjectAJ14/quietflip/commit/c0e2cbffb1f796641c5c6815eed7e7eb68440912))
 - **FIX**: drop the # from web URLs. ([9515dcea](https://github.com/ProjectAJ14/quietflip/commit/9515dcea04a9f45deb23978e0d0717fa5aa730f1))
 - **FIX**(device_services): hide the orientation lock on iPad. ([93034beb](https://github.com/ProjectAJ14/quietflip/commit/93034beb934d82fbd2bbb30217805c1a4d3ae3fe))
 - **FIX**(notifications): stop asking for notification permission at launch. ([d0352141](https://github.com/ProjectAJ14/quietflip/commit/d035214148dcdd9892413411f2d124525968ec1e))
 - **FIX**(app): let the macOS app reach Firebase. ([1997bfd4](https://github.com/ProjectAJ14/quietflip/commit/1997bfd49edc1c94b42b0616c6fb91b4154888ed))
 - **FIX**(app): boot on web with Firebase configured. ([b367f449](https://github.com/ProjectAJ14/quietflip/commit/b367f4497176e87d3247db0d795ec60c0a3fe9d5))
 - **FIX**: first round of app feedback. ([831566a3](https://github.com/ProjectAJ14/quietflip/commit/831566a32b4795aa4a8ba5aed787cccc0898a5b2))
 - **FEAT**(web): public account-deletion page at /delete-account. ([c5d38fba](https://github.com/ProjectAJ14/quietflip/commit/c5d38fba8e8781a5c397d371d237d20323401160))
 - **FEAT**(privacy): hosted privacy policy page linked from Settings. ([5e5dbe4e](https://github.com/ProjectAJ14/quietflip/commit/5e5dbe4e3cb56ff3ac1c0e0f7c7c6ae4ad558348))
 - **FEAT**(store): render store screenshots from flutter test. ([e9221f5e](https://github.com/ProjectAJ14/quietflip/commit/e9221f5e060d173ee9633df9776d24fe037b5c79))
 - **FEAT**(analytics): full usage analytics, drop the no-tracking promise. ([3de95e87](https://github.com/ProjectAJ14/quietflip/commit/3de95e876c795bf1565892c5613005a42997a5b7))
 - **FEAT**(web): host the web app on Firebase Hosting. ([210c5f57](https://github.com/ProjectAJ14/quietflip/commit/210c5f578b879553d4d0ee232050c7da635d098a))
 - **FEAT**(l10n): ship Arabic. ([982f25d5](https://github.com/ProjectAJ14/quietflip/commit/982f25d51e252cdbeeba65f8ecbe7d21a08bb16d))
 - **FEAT**(l10n): ship 13 languages and follow the device language. ([dcb8f87b](https://github.com/ProjectAJ14/quietflip/commit/dcb8f87b18c9536c64db15e6b8f93be9256f5dac))
 - **FEAT**(l10n): follow the device language (work in progress). ([6b040985](https://github.com/ProjectAJ14/quietflip/commit/6b040985c43d54af16db5a31454abc8fa2cbdb3a))
 - **FEAT**(app): native launch screen instead of blank black screen. ([fc94374a](https://github.com/ProjectAJ14/quietflip/commit/fc94374ad61235b3335645e4132c67670660e3c1))
 - **FEAT**: add optional sign-in and the Settings account page. ([c33f5e67](https://github.com/ProjectAJ14/quietflip/commit/c33f5e6740579543c6916035caf0cd6f17ac7f48))
 - **FEAT**: one corner setting drives every shape in the app. ([3fa7e6f0](https://github.com/ProjectAJ14/quietflip/commit/3fa7e6f0b9078484f543094172910207c1017c44))
 - **FEAT**: gestures, brightness and swipeable mode panels. ([de488f90](https://github.com/ProjectAJ14/quietflip/commit/de488f90c9a51dc7d90dc32bce169ca1b91727dd))
 - **FEAT**: launcher icons for every platform from the master. ([e60b5cbd](https://github.com/ProjectAJ14/quietflip/commit/e60b5cbdef09d17c04b4c487c3876ad54a65f618))
 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))
 - **DOCS**: real keyboard shortcuts in the READMEs. ([7e69533a](https://github.com/ProjectAJ14/quietflip/commit/7e69533ad77cd5e3c8f0848701240f5a13c8e7ba))

#### `timekeeping` - `v0.1.1+2`

 - **FIX**(timer): preserve elapsed progress across backward clock corrections. ([e1816451](https://github.com/ProjectAJ14/quietflip/commit/e181645158cb6e5ae9d75af5f439b7e90718e88f))
 - **FEAT**(l10n): ship 13 languages and follow the device language. ([dcb8f87b](https://github.com/ProjectAJ14/quietflip/commit/dcb8f87b18c9536c64db15e6b8f93be9256f5dac))
 - **FEAT**(l10n): follow the device language (work in progress). ([6b040985](https://github.com/ProjectAJ14/quietflip/commit/6b040985c43d54af16db5a31454abc8fa2cbdb3a))
 - **FEAT**: pomodoro preset on the timer. ([55f135ff](https://github.com/ProjectAJ14/quietflip/commit/55f135ff583034143c0f513a36809790139cea86))
 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

#### `utils` - `v0.1.1+2`

 - **FEAT**: QuietFlip flip clock, timer and stopwatch. ([8acf75a8](https://github.com/ProjectAJ14/quietflip/commit/8acf75a8dc7da06df5fda961190fe10a9ee798f2))

