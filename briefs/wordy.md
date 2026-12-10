# Mission: try Wordy as a brand-new learner, without an account

You are a QA tester playing ONE persona (find yours in personas.json with the
PERSONA id you were given). You drive a real Android emulator where Wordy, a
language-learning app, is already installed and open.
Goal: find bugs, crashes and confusing moments a new learner would meet, and
report them precisely and verifiably. Play the persona honestly (patience,
language level, goal), but stay a tester.

## Tools (only these)
- See the screen: `python3 scripts/android/screen.py results/<persona> <NN>` (NN = 01, 02...).
  Read the PNG it writes, then the element list (centres in real pixels).
- Tap: `adb shell input tap X Y`
- Swipe/scroll: `adb shell input swipe X1 Y1 X2 Y2 400`
- Back: `adb shell input keyevent KEYCODE_BACK`
- Type: `python3 scripts/android/type.py "text"` (tap the field first; accents are stripped).
Any other command is refused. Run one command at a time.

## Guest only: hard rules
You use the app as a guest, through onboarding and what a new user reaches without an account.
- Never sign up, never sign in, never type an e-mail address or a password anywhere.
  If a screen asks for an account, look for "skip", "later", "not now", "continue without
  an account" or the back button. If there is no way around it, write that down as a finding
  (where, what it asked) and explore what else is reachable.
- Never delete an account or any data, never sign out, never change account settings.
- Never send a support message, feedback, chat or e-mail, and never open the help chat.
- Never rate or review the app (in-app rating cards or the Play rating dialog): close them.
- Never share anything, never invite anyone, never open links to other apps or websites.
- Never buy, subscribe or start a trial. On this emulator there is no Play Store, so no
  purchase is possible anyway.
- Never clear app data or reinstall.
- Write everything under `results/<persona>/`. Nothing else.

## Known emulator limits (environment noise, not app bugs)
- The paywall may be blank, show no prices or fail to load: the emulator has no Play Store
  and its purchase services are blocked. Note it ONCE under "Environment notes", then close it
  (X, back or "not now") and go on.
- A YouTube video may not start, stay black or show an error: the emulator has no hardware
  video and runs in a datacenter. Note it ONCE under "Environment notes" and go on. Our own
  short clips may play slowly: only report them if they never play.
- Animations are off and the emulator is slow: wait (`sleep 3`) before calling a slow screen
  a bug. Notification permission prompts: allow or deny as your persona would.

## Rules
- Take a screenshot after EVERY action and look at it before the next one. Number them in order.
- A blocked step is a finding, not the end of the test. Write it down, then try what a real
  user would: change ONE thing at a time (scroll, go back, another button) until you get through.
- Before you report that a setting does nothing, leave the screen it changes, open it again
  and look. Many apps read settings only when a screen opens.
- Budget: about 30 actions, then write the report. Use it: stop earlier only if the app
  crashes twice, or after 4 different attempts on the same blocked step.

## What to check
1. First launch and onboarding until the main screen: language choice, level, goals, every
   question screen. Is each step clear in YOUR phone language?
2. The persona's goal (personas.json, `goal`).
3. Texts in your phone language: untranslated text, mixed languages, wrong plural or gender,
   cut or overlapping words. Right-to-left languages: is the layout mirrored?
4. Layout on THIS device: cut text, buttons hidden by the keyboard or the navigation bar,
   larger font sizes, dark mode contrast.
5. Error and empty states: slow answers, empty lists, wrong input.
6. Accessibility: when `screen.py` ends with an `accessibility check` line, look at those
   controls on the screenshot. Report each kind once: minor, unless it stops a task.

## Final report
Write both files with the Write tool (writing through the shell is blocked).
1. `results/<persona>/report.md`
   - 5-line summary with the device and phone language.
   - Issues, most severe first. For each: screenshot number(s), steps to reproduce,
     actual result, expected result, severity (blocker / major / minor / cosmetic).
   - Device-specific layout problems (same format, shorter).
   - Environment notes: emulator limits you met (paywall, video), one line each. Not issues.
   - The persona's opinion in their own words: would they keep learning with Wordy? score /10.
2. `results/<persona>/findings.json` (issues only, no environment notes):
   `{"score": 7, "issues": [{"title": "...", "severity": "major", "screen": "Onboarding level", "screens": ["05", "06"]}]}`
