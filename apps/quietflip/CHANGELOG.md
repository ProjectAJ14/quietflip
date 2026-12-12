## 0.1.3+4

 - **FIX**(auth): offer Apple sign-in on macOS and let users leave sign-in. ([60bc5b02](https://github.com/ProjectAJ14/quietflip/commit/60bc5b02d33b70bc3b4c8cbf339396b3ca89e4f0))
 - **FIX**(android): add release OAuth clients to google-services.json. ([9b7e6701](https://github.com/ProjectAJ14/quietflip/commit/9b7e67019548edfa43708addd1906e8ceebd8b3b))
 - **FEAT**: show a running timer or stopwatch outside the app. ([158179a8](https://github.com/ProjectAJ14/quietflip/commit/158179a8fcfcd5885413fa065282496a6a4088cd))
 - **DOCS**(store): record App Review notes for Apple's 2.1 information request. ([fabe6762](https://github.com/ProjectAJ14/quietflip/commit/fabe6762074384e29bfae4189a98c11b9d5a879a))

## 0.1.2+3

 - **FIX**(android): drop USE_EXACT_ALARM, request SCHEDULE_EXACT_ALARM on all versions. ([e62b9bb8](https://github.com/ProjectAJ14/quietflip/commit/e62b9bb8d019f38fcd073a9f99f492813b0271c3))
 - **DOCS**(store): record the 13 Google Play listing translations. ([dbe2bfb8](https://github.com/ProjectAJ14/quietflip/commit/dbe2bfb8c5aa8eae99fd91db3edd6622efc22e3b))
 - **DOCS**(store): record the App Store listing and its 13 translations. ([07ea24cb](https://github.com/ProjectAJ14/quietflip/commit/07ea24cbf266eaa17b5f1dfc6a348b1056d1f429))

## 0.1.1+2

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

