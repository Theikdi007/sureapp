# Sure App – Test Cases (English / မြန်မာ)

Modules: Authentication, Account Settings, Rewards, Orders. Status: Not run / Pass / Fail / Blocked.

## Authentication

### AUTH-01 · First launch shows onboarding slides
**ပထမဆုံးဖွင့်ချိန်တွင် Onboarding slide များ ပြသခြင်း**

- **Feature:** Onboarding · **Priority:** Medium · **Type:** Positive
- **Precondition:** Fresh install, not signed in
- **ကြိုတင်လိုအပ်ချက်:** App အသစ်တင်ထားပြီး အကောင့်မဝင်ရသေး

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open the app<br>2. Swipe / tap Next through every slide<br>3. Tap Get Started | 1. App ကိုဖွင့်ပါ<br>2. Slide တစ်ခုချင်းစီကို Next နှိပ်၍ ကြည့်ပါ<br>3. Get Started ကိုနှိပ်ပါ |

- **Expected:** Slides show in order; Get Started opens 'Log in with your phone' screen
- **မျှော်မှန်းရလဒ်:** Slide များ အစဉ်လိုက်ပေါ်ပြီး Get Started နှိပ်လျှင် 'Log in with your phone' စာမျက်နှာသို့ ရောက်ရမည်

### AUTH-02 · Skip onboarding
**Onboarding ကို Skip လုပ်ခြင်း**

- **Feature:** Onboarding · **Priority:** Low · **Type:** Positive
- **Precondition:** Fresh install
- **ကြိုတင်လိုအပ်ချက်:** App အသစ်တင်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open the app<br>2. Tap Skip on the first slide | 1. App ကိုဖွင့်ပါ<br>2. ပထမ slide တွင် Skip ကိုနှိပ်ပါ |

- **Expected:** Phone login screen opens directly; onboarding not shown again on next launch
- **မျှော်မှန်းရလဒ်:** ဖုန်းနံပါတ်ဖြင့် Login စာမျက်နှာသို့ တိုက်ရိုက်ရောက်ပြီး နောက်တစ်ကြိမ်ဖွင့်လျှင် Onboarding ထပ်မပေါ်ရ

### AUTH-03 · Continue is disabled for a too-short number
**ဖုန်းနံပါတ် တိုလွန်းပါက Continue နှိပ်မရခြင်း**

- **Feature:** Phone number · **Priority:** High · **Type:** Negative
- **Precondition:** On phone login screen
- **ကြိုတင်လိုအပ်ချက်:** ဖုန်းနံပါတ် Login စာမျက်နှာတွင် ရှိနေ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter fewer than 7 digits after +95 | 1. +95 နောက်တွင် ဂဏန်း ၇ လုံးအောက် ထည့်ပါ |

- **Expected:** Continue button stays disabled
- **မျှော်မှန်းရလဒ်:** Continue ခလုတ် နှိပ်၍မရ (disabled) ဖြစ်နေရမည်

### AUTH-04 · Leading 0 is ignored and max 10 digits
**ရှေ့ဆုံး 0 ကို လက်မခံခြင်းနှင့် အများဆုံး ဂဏန်း ၁၀ လုံးသာ ထည့်နိုင်ခြင်း**

- **Feature:** Phone number · **Priority:** Medium · **Type:** Edge
- **Precondition:** On phone login screen
- **ကြိုတင်လိုအပ်ချက်:** ဖုန်းနံပါတ် Login စာမျက်နှာတွင် ရှိနေ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Type 0 as the first digit<br>2. Type more than 10 digits<br>3. Tap backspace | 1. ပထမဂဏန်းအဖြစ် 0 ရိုက်ပါ<br>2. ဂဏန်း ၁၀ လုံးထက်ပို၍ ရိုက်ပါ<br>3. Backspace နှိပ်ပါ |

- **Expected:** First 0 is not added; input stops at 10 digits; number is grouped like 9 776 000 000; backspace removes last digit
- **မျှော်မှန်းရလဒ်:** ရှေ့ဆုံး 0 မဝင်ရ၊ ဂဏန်း ၁၀ လုံးတွင် ရပ်ရမည်၊ 9 776 000 000 ပုံစံဖြင့် ပြရမည်၊ Backspace သည် နောက်ဆုံးဂဏန်းကို ဖျက်ရမည်

### AUTH-05 · Invalid (non-Myanmar) mobile number
**မြန်မာဖုန်းနံပါတ် မဟုတ်သော နံပါတ် ထည့်ခြင်း**

- **Feature:** Phone number · **Priority:** High · **Type:** Negative
- **Precondition:** On phone login screen
- **ကြိုတင်လိုအပ်ချက်:** ဖုန်းနံပါတ် Login စာမျက်နှာတွင် ရှိနေ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter an invalid number, e.g. 1234567<br>2. Tap Continue | 1. မှားသောနံပါတ် ဥပမာ 1234567 ထည့်ပါ<br>2. Continue နှိပ်ပါ |

- **Expected:** Error: 'Enter a Myanmar mobile number, like 09 7xx xxx xxx.'; box border turns red
- **မျှော်မှန်းရလဒ်:** 'Enter a Myanmar mobile number, like 09 7xx xxx xxx.' error ပေါ်ပြီး box အနားသတ် အနီရောင်ဖြစ်ရမည်

### AUTH-06 · Registered member goes to Enter PIN
**အကောင့်ရှိပြီးသား member သည် PIN ထည့်ရန် စာမျက်နှာသို့ ရောက်ခြင်း**

- **Feature:** Login · **Priority:** High · **Type:** Positive
- **Precondition:** Phone is a registered iSure member with a PIN
- **ကြိုတင်လိုအပ်ချက်:** iSure တွင် PIN ဖြင့် register ပြီးသား ဖုန်းနံပါတ်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter the registered number<br>2. Tap Continue | 1. Register ပြီးသား နံပါတ်ကို ထည့်ပါ<br>2. Continue နှိပ်ပါ |

- **Expected:** 'Welcome back' / 'Enter your PIN' screen opens; no OTP is sent
- **မျှော်မှန်းရလဒ်:** 'Welcome back' / 'Enter your PIN' စာမျက်နှာ ပေါ်ရမည်၊ OTP မပို့ရ

### AUTH-07 · Log in with the correct PIN
**မှန်ကန်သော PIN ဖြင့် Login ဝင်ခြင်း**

- **Feature:** Login · **Priority:** High · **Type:** Positive
- **Precondition:** On Enter PIN screen
- **ကြိုတင်လိုအပ်ချက်:** Enter PIN စာမျက်နှာတွင် ရှိနေ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter the correct 6-digit PIN<br>2. Tap Log in | 1. မှန်ကန်သော ဂဏန်း ၆ လုံး PIN ထည့်ပါ<br>2. Log in နှိပ်ပါ |

- **Expected:** Member is signed in and lands on Home; name and tier appear on Profile
- **မျှော်မှန်းရလဒ်:** Login အောင်မြင်ပြီး Home သို့ရောက်ရမည်၊ Profile တွင် အမည်နှင့် Tier ပြရမည်

### AUTH-08 · Log in with a wrong PIN
**မှားယွင်းသော PIN ဖြင့် Login ဝင်ခြင်း**

- **Feature:** Login · **Priority:** High · **Type:** Negative
- **Precondition:** On Enter PIN screen
- **ကြိုတင်လိုအပ်ချက်:** Enter PIN စာမျက်နှာတွင် ရှိနေ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter a wrong 6-digit PIN<br>2. Tap Log in | 1. မှားသော PIN ထည့်ပါ<br>2. Log in နှိပ်ပါ |

- **Expected:** Error 'Incorrect password. Try again.'; user stays on the screen
- **မျှော်မှန်းရလဒ်:** 'Incorrect password. Try again.' error ပေါ်ပြီး ထိုစာမျက်နှာတွင်ပဲ ဆက်ရှိနေရမည်

### AUTH-09 · New number receives OTP
**နံပါတ်အသစ်ဖြင့် OTP ရရှိခြင်း**

- **Feature:** Sign up / OTP · **Priority:** High · **Type:** Positive
- **Precondition:** Number is not registered (or has no PIN yet)
- **ကြိုတင်လိုအပ်ချက်:** Register မလုပ်ရသေးသော (PIN မရှိသေးသော) နံပါတ်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter the new number<br>2. Tap Continue | 1. နံပါတ်အသစ် ထည့်ပါ<br>2. Continue နှိပ်ပါ |

- **Expected:** SMS with a 6-digit code is received; 'Verify your number' screen opens with a Resend countdown
- **မျှော်မှန်းရလဒ်:** ဂဏန်း ၆ လုံး SMS ကုဒ် ရောက်လာပြီး 'Verify your number' စာမျက်နှာနှင့် Resend countdown ပေါ်ရမည်

### AUTH-10 · Correct OTP verifies automatically
**OTP မှန်ကန်ပါက အလိုအလျောက် Verify ဖြစ်ခြင်း**

- **Feature:** Sign up / OTP · **Priority:** High · **Type:** Positive
- **Precondition:** On Verify your number screen
- **ကြိုတင်လိုအပ်ချက်:** Verify your number စာမျက်နှာတွင် ရှိနေ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Type the 6-digit code from SMS | 1. SMS မှ ဂဏန်း ၆ လုံးကုဒ် ရိုက်ပါ |

- **Expected:** Code verifies on the 6th digit (no extra tap) and 'Create a PIN' screen opens
- **မျှော်မှန်းရလဒ်:** ၆ လုံးမြောက် ရိုက်ပြီးသည်နှင့် အလိုအလျောက် verify ဖြစ်ပြီး 'Create a PIN' စာမျက်နှာ ပေါ်ရမည်

### AUTH-11 · Wrong OTP
**OTP မှားယွင်းခြင်း**

- **Feature:** Sign up / OTP · **Priority:** High · **Type:** Negative
- **Precondition:** On Verify your number screen
- **ကြိုတင်လိုအပ်ချက်:** Verify your number စာမျက်နှာတွင် ရှိနေ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Type a wrong 6-digit code | 1. မှားသော ကုဒ် ၆ လုံး ရိုက်ပါ |

- **Expected:** Error 'That code isn't right. Check the SMS and try again.'
- **မျှော်မှန်းရလဒ်:** 'That code isn't right. Check the SMS and try again.' error ပေါ်ရမည်

### AUTH-12 · Expired OTP
**သက်တမ်းကုန်သွားသော OTP**

- **Feature:** Sign up / OTP · **Priority:** Medium · **Type:** Negative
- **Precondition:** OTP received but not used until it expired
- **ကြိုတင်လိုအပ်ချက်:** OTP ရပြီး သက်တမ်းကုန်သည်အထိ မသုံးဘဲ ထားခဲ့

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Type the old code | 1. ကုဒ်အဟောင်းကို ရိုက်ပါ |

- **Expected:** Error 'That code has expired. Ask for a new one.'
- **မျှော်မှန်းရလဒ်:** 'That code has expired. Ask for a new one.' error ပေါ်ရမည်

### AUTH-13 · Resend OTP after countdown
**Countdown ပြီးမှ OTP ပြန်ပို့ခြင်း**

- **Feature:** Sign up / OTP · **Priority:** Medium · **Type:** Positive
- **Precondition:** On Verify your number screen
- **ကြိုတင်လိုအပ်ချက်:** Verify your number စာမျက်နှာတွင် ရှိနေ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Try to tap Resend while 'Resend in Ns' shows<br>2. Wait for countdown to end<br>3. Tap Resend | 1. 'Resend in Ns' ပြနေစဉ် Resend နှိပ်ကြည့်ပါ<br>2. Countdown ပြီးသည်အထိ စောင့်ပါ<br>3. Resend နှိပ်ပါ |

- **Expected:** Resend is disabled during countdown; after it, 'Sending…' then 'A new code is on its way' and a new SMS arrives
- **မျှော်မှန်းရလဒ်:** Countdown အတွင်း နှိပ်မရရ၊ ပြီးနောက် 'Sending…' → 'A new code is on its way' ပေါ်ပြီး SMS အသစ်ရောက်ရမည်

### AUTH-14 · Daily OTP limit reached
**တစ်ရက်အတွက် OTP ကန့်သတ်ချက် ပြည့်ခြင်း**

- **Feature:** Sign up / OTP · **Priority:** Low · **Type:** Negative
- **Precondition:** Many OTPs already requested today for this number
- **ကြိုတင်လိုအပ်ချက်:** ယနေ့ ထိုနံပါတ်အတွက် OTP အကြိမ်များစွာ တောင်းပြီး

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Request another OTP (Continue or Resend) | 1. OTP ထပ်တောင်းပါ (Continue သို့မဟုတ် Resend) |

- **Expected:** Error 'That's the most codes for today. Try again tomorrow.'
- **မျှော်မှန်းရလဒ်:** 'That's the most codes for today. Try again tomorrow.' error ပေါ်ရမည်

### AUTH-15 · Create PIN button disabled until both fields valid
**PIN နှစ်ကွက်လုံး မပြည့်မချင်း Create PIN ခလုတ် နှိပ်မရခြင်း**

- **Feature:** Create PIN · **Priority:** High · **Type:** Negative
- **Precondition:** On Create a PIN screen
- **ကြိုတင်လိုအပ်ချက်:** Create a PIN စာမျက်နှာတွင် ရှိနေ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter 5 digits in New PIN<br>2. Try letters / symbols<br>3. Enter 6 digits in both fields | 1. New PIN တွင် ဂဏန်း ၅ လုံး ထည့်ပါ<br>2. စာလုံး/သင်္ကေတ ရိုက်ကြည့်ပါ<br>3. နှစ်ကွက်လုံးတွင် ဂဏန်း ၆ လုံးစီ ထည့်ပါ |

- **Expected:** Only digits accepted; button enabled only when both fields have 6 digits
- **မျှော်မှန်းရလဒ်:** ဂဏန်းသာ လက်ခံရမည်၊ နှစ်ကွက်လုံး ၆ လုံးပြည့်မှ ခလုတ် နှိပ်လို့ရရမည်

### AUTH-16 · PIN and Confirm PIN do not match
**PIN နှင့် Confirm PIN မတူညီခြင်း**

- **Feature:** Create PIN · **Priority:** High · **Type:** Negative
- **Precondition:** On Create a PIN screen
- **ကြိုတင်လိုအပ်ချက်:** Create a PIN စာမျက်နှာတွင် ရှိနေ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter 123456 as New PIN<br>2. Enter 654321 as Confirm PIN<br>3. Tap Create PIN | 1. New PIN တွင် 123456 ထည့်ပါ<br>2. Confirm PIN တွင် 654321 ထည့်ပါ<br>3. Create PIN နှိပ်ပါ |

- **Expected:** Error 'PINs don't match'; account not created
- **မျှော်မှန်းရလဒ်:** 'PINs don't match' error ပေါ်ပြီး အကောင့် မဖန်တီးရ

### AUTH-17 · Create PIN and sign in (new member)
**PIN အသစ်ဖန်တီးပြီး Login ဝင်ခြင်း (Member အသစ်)**

- **Feature:** Create PIN · **Priority:** High · **Type:** Positive
- **Precondition:** OTP verified for a new number
- **ကြိုတင်လိုအပ်ချက်:** နံပါတ်အသစ်အတွက် OTP verify ပြီး

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter the same 6-digit PIN twice<br>2. Tap Create PIN<br>3. Log out, then log in with phone + new PIN | 1. တူညီသော PIN ၆ လုံးကို နှစ်ကြိမ် ထည့်ပါ<br>2. Create PIN နှိပ်ပါ<br>3. Log out လုပ်ပြီး ဖုန်း + PIN အသစ်ဖြင့် ပြန်ဝင်ပါ |

- **Expected:** Toast 'PIN created — next login is just phone + PIN, no OTP'; user lands on Home; next login asks only PIN
- **မျှော်မှန်းရလဒ်:** 'PIN created — next login is just phone + PIN, no OTP' ပေါ်ပြီး Home ရောက်ရမည်၊ နောက်တစ်ကြိမ် PIN သာ တောင်းရမည်

### AUTH-18 · Reset a forgotten PIN
**မေ့သွားသော PIN ကို ပြန်လည်သတ်မှတ်ခြင်း**

- **Feature:** Forgot PIN · **Priority:** High · **Type:** Positive
- **Precondition:** Registered member on Enter PIN screen
- **ကြိုတင်လိုအပ်ချက်:** Register ပြီးသား member၊ Enter PIN စာမျက်နှာတွင်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Forgot PIN?<br>2. Enter the OTP from SMS<br>3. Set a new 6-digit PIN twice and tap Save PIN<br>4. Log in with the new PIN | 1. Forgot PIN? နှိပ်ပါ<br>2. SMS မှ OTP ထည့်ပါ<br>3. PIN အသစ် ၆ လုံးကို နှစ်ကြိမ်ထည့်ပြီး Save PIN နှိပ်ပါ<br>4. PIN အသစ်ဖြင့် Login ဝင်ပါ |

- **Expected:** 'Sending code…' then OTP screen; after save 'PIN updated — log in with your phone and new PIN'; old PIN no longer works (also in iSure app)
- **မျှော်မှန်းရလဒ်:** 'Sending code…' → OTP စာမျက်နှာ၊ သိမ်းပြီးနောက် 'PIN updated — log in with your phone and new PIN' ပေါ်ရမည်၊ PIN အဟောင်း (iSure app တွင်လည်း) မရတော့ရ

### AUTH-19 · OTP ticket expires on Create PIN screen
**Create PIN စာမျက်နှာတွင် ကြာလွန်း၍ ticket သက်တမ်းကုန်ခြင်း**

- **Feature:** Create PIN · **Priority:** Low · **Type:** Edge
- **Precondition:** OTP verified, then waited more than 10 minutes
- **ကြိုတင်လိုအပ်ချက်:** OTP verify ပြီး ၁၀ မိနစ်ထက်ပို စောင့်ခဲ့

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter PIN twice<br>2. Tap Create PIN / Save PIN | 1. PIN နှစ်ကြိမ် ထည့်ပါ<br>2. Create PIN / Save PIN နှိပ်ပါ |

- **Expected:** Error 'That code has expired. Ask for a new one.' and user is sent back to request a new code
- **မျှော်မှန်းရလဒ်:** 'That code has expired. Ask for a new one.' error ပေါ်ပြီး ကုဒ်အသစ် ပြန်တောင်းရန် ပို့ပေးရမည်

### AUTH-20 · Stay signed in after app restart
**App ပိတ်ပြီး ပြန်ဖွင့်လျှင် Login ဆက်ရှိနေခြင်း**

- **Feature:** Session · **Priority:** High · **Type:** Positive
- **Precondition:** Signed in
- **ကြိုတင်လိုအပ်ချက်:** Login ဝင်ထားပြီး

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Force close the app<br>2. Open the app again | 1. App ကို အပြီးပိတ်ပါ<br>2. ပြန်ဖွင့်ပါ |

- **Expected:** Home opens without asking phone / PIN again
- **မျှော်မှန်းရလဒ်:** ဖုန်း/PIN ထပ်မတောင်းဘဲ Home ပေါ်ရမည်

### AUTH-21 · Expired access token refreshes silently
**Access token သက်တမ်းကုန်လျှင် အလိုအလျောက် refresh ဖြစ်ခြင်း**

- **Feature:** Session · **Priority:** High · **Type:** Edge
- **Precondition:** Signed in; leave app idle more than 15 minutes
- **ကြိုတင်လိုအပ်ချက်:** Login ဝင်ထားပြီး ၁၅ မိနစ်ထက်ပို မသုံးဘဲ ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Return to the app<br>2. Open Orders / Rewards / Profile | 1. App သို့ ပြန်လာပါ<br>2. Orders / Rewards / Profile ဖွင့်ပါ |

- **Expected:** Data loads normally; no sign-in screen, no error
- **မျှော်မှန်းရလဒ်:** ဒေတာ ပုံမှန်တက်ရမည်၊ Login စာမျက်နှာ သို့မဟုတ် error မပေါ်ရ

### AUTH-22 · Signed out from another device / refresh invalid
**အခြားစက်မှ signed out ဖြစ်ခြင်း / refresh token မမှန်ခြင်း**

- **Feature:** Session · **Priority:** Medium · **Type:** Negative
- **Precondition:** Same account signed in on more than 5 devices (oldest gets signed out)
- **ကြိုတင်လိုအပ်ချက်:** တူညီသောအကောင့်ကို စက် ၅ လုံးထက်ပို၍ ဝင်ထား (အဟောင်းဆုံး signed out ဖြစ်)

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. On the oldest device, open any member screen | 1. အဟောင်းဆုံးစက်တွင် member စာမျက်နှာ တစ်ခုခု ဖွင့်ပါ |

- **Expected:** User is taken to phone sign-in with 'You were signed out on this device. Sign in again.' (or 'Your sign-in expired…')
- **မျှော်မှန်းရလဒ်:** 'You were signed out on this device. Sign in again.' ဖြင့် ဖုန်း Login စာမျက်နှာသို့ ရောက်ရမည်

### AUTH-23 · Log out with confirmation
**အတည်ပြုပြီး Log out လုပ်ခြင်း**

- **Feature:** Logout · **Priority:** High · **Type:** Positive
- **Precondition:** Signed in, on Profile
- **ကြိုတင်လိုအပ်ချက်:** Login ဝင်ထားပြီး Profile တွင်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Log out<br>2. Tap Cancel<br>3. Tap Log out again and confirm<br>4. Press Android back | 1. Log out နှိပ်ပါ<br>2. Cancel နှိပ်ပါ<br>3. Log out ကို ထပ်နှိပ်ပြီး အတည်ပြုပါ<br>4. Android back နှိပ်ပါ |

- **Expected:** 'Log out?' dialog; Cancel keeps session; confirm opens phone login; back does not return to member screens; push stops
- **မျှော်မှန်းရလဒ်:** 'Log out?' dialog ပေါ်ရမည်၊ Cancel ဆိုလျှင် ဆက်ရှိ၊ အတည်ပြုလျှင် Login စာမျက်နှာသို့ ရောက်ပြီး back နှိပ်၍ member စာမျက်နှာ ပြန်မရောက်ရ၊ push မလာတော့ရ

### AUTH-24 · Turn on App Lock
**App Lock ဖွင့်ခြင်း**

- **Feature:** App Lock · **Priority:** High · **Type:** Positive
- **Precondition:** Device has Face ID / fingerprint / screen lock set
- **ကြိုတင်လိုအပ်ချက်:** ဖုန်းတွင် Face ID / လက်ဗွေ / screen lock သတ်မှတ်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Profile > App Lock > turn on<br>2. Verify with biometrics<br>3. Force close and reopen app | 1. Profile > App Lock > ဖွင့်ပါ<br>2. Biometric ဖြင့် အတည်ပြုပါ<br>3. App ကိုပိတ်ပြီး ပြန်ဖွင့်ပါ |

- **Expected:** 'Sure is locked' screen appears at launch; Unlock with Face ID / fingerprint opens the app
- **မျှော်မှန်းရလဒ်:** ဖွင့်ချိန်တွင် 'Sure is locked' ပေါ်ပြီး Face ID / လက်ဗွေဖြင့် Unlock လုပ်မှ app ဝင်ရမည်

### AUTH-25 · Relock after 1+ minute in background (AU-12)
**Background တွင် ၁ မိနစ်ကျော်ပါက ပြန် Lock ဖြစ်ခြင်း (AU-12)**

- **Feature:** App Lock · **Priority:** Medium · **Type:** Edge
- **Precondition:** App Lock is on
- **ကြိုတင်လိုအပ်ချက်:** App Lock ဖွင့်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Send app to background for < 1 minute, return<br>2. Send app to background for > 1 minute, return | 1. App ကို ၁ မိနစ်အောက် background ထားပြီး ပြန်လာပါ<br>2. ၁ မိနစ်ကျော် background ထားပြီး ပြန်လာပါ |

- **Expected:** < 1 min: no lock; > 1 min: lock screen asks again
- **မျှော်မှန်းရလဒ်:** ၁ မိနစ်အောက် - Lock မတောင်းရ၊ ၁ မိနစ်ကျော် - Lock ပြန်တောင်းရမည်

### AUTH-26 · Unlock with PIN fallback
**Biometric မရလျှင် PIN ဖြင့် ဝင်ခြင်း**

- **Feature:** App Lock · **Priority:** Medium · **Type:** Positive
- **Precondition:** App Lock on; lock screen showing
- **ကြိုတင်လိုအပ်ချက်:** App Lock ဖွင့်ထားပြီး Lock စာမျက်နှာ ပေါ်နေ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Cancel biometric prompt<br>2. Tap Sign in with PIN<br>3. Enter correct PIN | 1. Biometric prompt ကို Cancel လုပ်ပါ<br>2. Sign in with PIN နှိပ်ပါ<br>3. PIN မှန် ထည့်ပါ |

- **Expected:** App unlocks after correct PIN; wrong PIN shows an error
- **မျှော်မှန်းရလဒ်:** PIN မှန်လျှင် app ပွင့်ရမည်၊ PIN မှားလျှင် error ပြရမည်

### AUTH-27 · App Lock without device screen lock
**ဖုန်းတွင် screen lock မရှိဘဲ App Lock ဖွင့်ခြင်း**

- **Feature:** App Lock · **Priority:** Low · **Type:** Negative
- **Precondition:** Device has no screen lock / biometrics
- **ကြိုတင်လိုအပ်ချက်:** ဖုန်းတွင် screen lock / biometric မသတ်မှတ်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Profile > App Lock > turn on | 1. Profile > App Lock > ဖွင့်ကြည့်ပါ |

- **Expected:** Message 'Set up a screen lock, Face ID or fingerprint on your phone first'; toggle stays off
- **မျှော်မှန်းရလဒ်:** 'Set up a screen lock, Face ID or fingerprint on your phone first' ပေါ်ပြီး toggle off အတိုင်းရှိရမည်

### AUTH-28 · No internet on sign-in
**Login ဝင်စဉ် အင်တာနက် မရှိခြင်း**

- **Feature:** Error handling · **Priority:** Medium · **Type:** Negative
- **Precondition:** Airplane mode on
- **ကြိုတင်လိုအပ်ချက်:** Airplane mode ဖွင့်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter a valid number<br>2. Tap Continue | 1. နံပါတ်မှန် ထည့်ပါ<br>2. Continue နှိပ်ပါ |

- **Expected:** Error 'Something went wrong. Try again.'; app does not crash; works after network is back
- **မျှော်မှန်းရလဒ်:** 'Something went wrong. Try again.' ပေါ်ရမည်၊ app crash မဖြစ်ရ၊ အင်တာနက်ပြန်ရလျှင် အလုပ်လုပ်ရမည်

### AUTH-29 · Force update screen
**App version အဟောင်းဖြစ်၍ Update လုပ်ခိုင်းခြင်း**

- **Feature:** Error handling · **Priority:** Low · **Type:** Negative
- **Precondition:** Old app version below server minimum
- **ကြိုတင်လိုအပ်ချက်:** Server ၏ အနည်းဆုံး version အောက် app အဟောင်း

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open the app | 1. App ကို ဖွင့်ပါ |

- **Expected:** 'Update required' screen with store link; app cannot be used until updated
- **မျှော်မှန်းရလဒ်:** 'Update required' စာမျက်နှာ ပေါ်ပြီး update မလုပ်မချင်း သုံးမရရ

## Account Settings

### ACC-01 · Open Account settings
**Account settings ဖွင့်ခြင်း**

- **Feature:** Account settings · **Priority:** High · **Type:** Positive
- **Precondition:** Signed in
- **ကြိုတင်လိုအပ်ချက်:** Login ဝင်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Profile > Account & Security | 1. Profile > Account & Security နှိပ်ပါ |

- **Expected:** Shows Profile photo, Personal details (Full name, Phone, Email, Date of birth, State/Region, Township), Security (Change PIN) and My address
- **မျှော်မှန်းရလဒ်:** Profile photo၊ Personal details (Full name, Phone, Email, Date of birth, State/Region, Township)၊ Security (Change PIN) နှင့် My address များ ပြရမည်

### ACC-02 · Edit full name
**အမည် ပြင်ဆင်ခြင်း**

- **Feature:** Personal details · **Priority:** High · **Type:** Positive
- **Precondition:** On Account settings
- **ကြိုတင်လိုအပ်ချက်:** Account settings တွင်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Change Full name<br>2. Tap Save Changes<br>3. Go back to Profile | 1. Full name ကို ပြင်ပါ<br>2. Save Changes နှိပ်ပါ<br>3. Profile သို့ ပြန်သွားပါ |

- **Expected:** Toast 'Profile saved'; new name shows on Profile header (and in iSure app)
- **မျှော်မှန်းရလဒ်:** 'Profile saved' ပေါ်ပြီး Profile ခေါင်းစီးတွင် (iSure app တွင်လည်း) အမည်အသစ် ပြရမည်

### ACC-03 · Empty full name
**အမည် အလွတ်ထားခြင်း**

- **Feature:** Personal details · **Priority:** Medium · **Type:** Negative
- **Precondition:** On Account settings
- **ကြိုတင်လိုအပ်ချက်:** Account settings တွင်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Clear Full name<br>2. Tap Save Changes | 1. Full name ကို ဖျက်ပါ<br>2. Save Changes နှိပ်ပါ |

- **Expected:** Field error is shown; profile is not saved
- **မျှော်မှန်းရလဒ်:** Field error ပြရမည်၊ Profile မသိမ်းရ

### ACC-04 · Invalid email format
**Email ပုံစံ မှားခြင်း**

- **Feature:** Personal details · **Priority:** Medium · **Type:** Negative
- **Precondition:** On Account settings
- **ကြိုတင်လိုအပ်ချက်:** Account settings တွင်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter 'abc@' in Email<br>2. Tap Save Changes | 1. Email တွင် 'abc@' ထည့်ပါ<br>2. Save Changes နှိပ်ပါ |

- **Expected:** Field error under Email; not saved
- **မျှော်မှန်းရလဒ်:** Email အောက်တွင် error ပြပြီး မသိမ်းရ

### ACC-05 · Set date of birth
**မွေးနေ့ သတ်မှတ်ခြင်း**

- **Feature:** Personal details · **Priority:** Medium · **Type:** Positive
- **Precondition:** On Account settings
- **ကြိုတင်လိုအပ်ချက်:** Account settings တွင်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Date of birth<br>2. Choose a date<br>3. Tap Save Changes | 1. Date of birth နှိပ်ပါ<br>2. ရက်စွဲ ရွေးပါ<br>3. Save Changes နှိပ်ပါ |

- **Expected:** Date saved and shown correctly; future dates cannot be selected
- **မျှော်မှန်းရလဒ်:** ရက်စွဲ သိမ်းပြီး မှန်ကန်စွာ ပြရမည်၊ အနာဂတ်ရက် ရွေးမရရ

### ACC-06 · Birthday greeting in birthday month
**မွေးလတွင် မွေးနေ့ ဆုတောင်းစာ ပြခြင်း**

- **Feature:** Personal details · **Priority:** Low · **Type:** Edge
- **Precondition:** Member's birthday is in the current month
- **ကြိုတင်လိုအပ်ချက်:** Member ၏ မွေးနေ့သည် ယခုလ ဖြစ်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open Profile | 1. Profile ဖွင့်ပါ |

- **Expected:** 'Happy birthday! 🎉' is shown; not shown in other months
- **မျှော်မှန်းရလဒ်:** 'Happy birthday! 🎉' ပြရမည်၊ အခြားလများတွင် မပြရ

### ACC-07 · Choose State/Region and Township
**တိုင်း/ပြည်နယ် နှင့် မြို့နယ် ရွေးခြင်း**

- **Feature:** Personal details · **Priority:** Medium · **Type:** Positive
- **Precondition:** On Account settings
- **ကြိုတင်လိုအပ်ချက်:** Account settings တွင်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Select State / Region<br>2. Select Township<br>3. Save Changes | 1. State / Region ရွေးပါ<br>2. Township ရွေးပါ<br>3. Save Changes နှိပ်ပါ |

- **Expected:** Township list matches the chosen region; values saved
- **မျှော်မှန်းရလဒ်:** ရွေးထားသော တိုင်းနှင့်ကိုက်ညီသည့် မြို့နယ်များသာ ပြရမည်၊ သိမ်းရမည်

### ACC-08 · Phone number cannot be changed
**ဖုန်းနံပါတ် ပြောင်းမရခြင်း**

- **Feature:** Personal details · **Priority:** Medium · **Type:** Negative
- **Precondition:** On Account settings
- **ကြိုတင်လိုအပ်ချက်:** Account settings တွင်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap the Phone field | 1. Phone field ကို နှိပ်ပါ |

- **Expected:** Field is read-only; hint 'To change your number, visit any SureStore branch.'
- **မျှော်မှန်းရလဒ်:** ပြင်မရ (read-only) ဖြစ်ပြီး 'To change your number, visit any SureStore branch.' ပြရမည်

### ACC-09 · Upload profile photo
**Profile ဓာတ်ပုံ တင်ခြင်း**

- **Feature:** Profile photo · **Priority:** Medium · **Type:** Positive
- **Precondition:** On Account settings; JPEG/PNG under 5 MB
- **ကြိုတင်လိုအပ်ချက်:** Account settings တွင်၊ 5 MB အောက် JPEG/PNG ပုံ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Add a photo / Change photo<br>2. Pick from gallery or take a photo | 1. Add a photo / Change photo နှိပ်ပါ<br>2. Gallery မှရွေး သို့မဟုတ် ဓာတ်ပုံရိုက်ပါ |

- **Expected:** Toast 'Photo updated'; new photo on Account and Profile
- **မျှော်မှန်းရလဒ်:** 'Photo updated' ပေါ်ပြီး Account နှင့် Profile တွင် ပုံအသစ် ပြရမည်

### ACC-10 · Photo larger than 5 MB
**5 MB ထက်ကြီးသော ဓာတ်ပုံ**

- **Feature:** Profile photo · **Priority:** Low · **Type:** Negative
- **Precondition:** Image file > 5 MB
- **ကြိုတင်လိုအပ်ချက်:** 5 MB ထက်ကြီးသော ပုံ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Choose the large image | 1. ပုံကြီးကို ရွေးပါ |

- **Expected:** Error 'That file is too large. Photos can be up to 5 MB.' (unless app compresses it)
- **မျှော်မှန်းရလဒ်:** 'That file is too large. Photos can be up to 5 MB.' error ပြရမည် (app က ချုံ့ပေးလျှင် တင်နိုင်ရမည်)

### ACC-11 · Camera / photo permission denied
**Camera / Photo ခွင့်ပြုချက် ငြင်းခြင်း**

- **Feature:** Profile photo · **Priority:** Low · **Type:** Negative
- **Precondition:** Permission denied in phone settings
- **ကြိုတင်လိုအပ်ချက်:** ဖုန်း Settings တွင် ခွင့်ပြုချက် ပိတ်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Change photo | 1. Change photo နှိပ်ပါ |

- **Expected:** Friendly message, no crash; user can open Settings
- **မျှော်မှန်းရလဒ်:** Crash မဖြစ်ဘဲ နားလည်လွယ်သော message ပြရမည်

### ACC-12 · Change PIN successfully
**PIN အောင်မြင်စွာ ပြောင်းခြင်း**

- **Feature:** Change PIN · **Priority:** High · **Type:** Positive
- **Precondition:** On Account settings
- **ကြိုတင်လိုအပ်ချက်:** Account settings တွင်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Change PIN<br>2. Enter Current PIN, New PIN and Confirm new PIN<br>3. Tap Update PIN<br>4. Log out and log in with the new PIN | 1. Change PIN နှိပ်ပါ<br>2. Current PIN၊ New PIN နှင့် Confirm new PIN ထည့်ပါ<br>3. Update PIN နှိပ်ပါ<br>4. Log out လုပ်ပြီး PIN အသစ်ဖြင့် ပြန်ဝင်ပါ |

- **Expected:** 'PIN updated'; new PIN works, old PIN fails
- **မျှော်မှန်းရလဒ်:** 'PIN updated' ပေါ်ရမည်၊ PIN အသစ် ရရမည်၊ PIN အဟောင်း မရရ

### ACC-13 · Wrong current PIN
**လက်ရှိ PIN မှားခြင်း**

- **Feature:** Change PIN · **Priority:** High · **Type:** Negative
- **Precondition:** Change PIN sheet open
- **ကြိုတင်လိုအပ်ချက်:** Change PIN ဖွင့်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter a wrong Current PIN<br>2. Enter valid New / Confirm<br>3. Tap Update PIN | 1. Current PIN မှား ထည့်ပါ<br>2. New / Confirm မှန်ထည့်ပါ<br>3. Update PIN နှိပ်ပါ |

- **Expected:** Error 'Incorrect password. Try again.'; PIN not changed
- **မျှော်မှန်းရလဒ်:** 'Incorrect password. Try again.' ပေါ်ပြီး PIN မပြောင်းရ

### ACC-14 · New PIN same as current
**PIN အသစ်သည် လက်ရှိ PIN နှင့် တူနေခြင်း**

- **Feature:** Change PIN · **Priority:** Medium · **Type:** Negative
- **Precondition:** Change PIN sheet open
- **ကြိုတင်လိုအပ်ချက်:** Change PIN ဖွင့်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter the current PIN in all three fields<br>2. Tap Update PIN | 1. အကွက် ၃ ကွက်လုံးတွင် လက်ရှိ PIN ထည့်ပါ<br>2. Update PIN နှိပ်ပါ |

- **Expected:** Error 'New password must be different from the current one.'
- **မျှော်မှန်းရလဒ်:** 'New password must be different from the current one.' error ပေါ်ရမည်

### ACC-15 · New PIN and confirm mismatch
**PIN အသစ်နှင့် Confirm မတူခြင်း**

- **Feature:** Change PIN · **Priority:** Medium · **Type:** Negative
- **Precondition:** Change PIN sheet open
- **ကြိုတင်လိုအပ်ချက်:** Change PIN ဖွင့်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter different New PIN and Confirm new PIN<br>2. Tap Update PIN | 1. New PIN နှင့် Confirm new PIN မတူအောင် ထည့်ပါ<br>2. Update PIN နှိပ်ပါ |

- **Expected:** Mismatch error; PIN not changed
- **မျှော်မှန်းရလဒ်:** မကိုက်ညီကြောင်း error ပြပြီး PIN မပြောင်းရ

### ACC-16 · Add a new address
**လိပ်စာအသစ် ထည့်ခြင်း**

- **Feature:** Address · **Priority:** High · **Type:** Positive
- **Precondition:** On Account settings
- **ကြိုတင်လိုအပ်ချက်:** Account settings တွင်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Add address<br>2. Fill Label, Address, City, Township (note optional)<br>3. Tap Save Address | 1. Add address နှိပ်ပါ<br>2. Label၊ Address၊ City၊ Township ဖြည့်ပါ (note မဖြည့်လည်းရ)<br>3. Save Address နှိပ်ပါ |

- **Expected:** Toast 'Address saved'; address appears in My address and at checkout
- **မျှော်မှန်းရလဒ်:** 'Address saved' ပေါ်ပြီး My address နှင့် Checkout တွင် ပေါ်ရမည်

### ACC-17 · Add address with required fields empty
**မဖြစ်မနေ ဖြည့်ရမည့်အကွက် အလွတ်ဖြင့် လိပ်စာထည့်ခြင်း**

- **Feature:** Address · **Priority:** Medium · **Type:** Negative
- **Precondition:** Add New Address sheet open
- **ကြိုတင်လိုအပ်ချက်:** Add New Address ဖွင့်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Leave Address / Township empty<br>2. Tap Save Address | 1. Address / Township အလွတ်ထားပါ<br>2. Save Address နှိပ်ပါ |

- **Expected:** Field errors shown; address not saved
- **မျှော်မှန်းရလဒ်:** Field error ပြပြီး မသိမ်းရ

### ACC-18 · Edit an address
**လိပ်စာ ပြင်ဆင်ခြင်း**

- **Feature:** Address · **Priority:** Medium · **Type:** Positive
- **Precondition:** At least one saved address
- **ကြိုတင်လိုအပ်ချက်:** လိပ်စာ အနည်းဆုံး ၁ ခု ရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap an address<br>2. Change fields<br>3. Tap Update Address | 1. လိပ်စာကို နှိပ်ပါ<br>2. ပြင်ပါ<br>3. Update Address နှိပ်ပါ |

- **Expected:** Toast 'Address updated'; changes shown
- **မျှော်မှန်းရလဒ်:** 'Address updated' ပေါ်ပြီး ပြင်ထားသည်များ ပြရမည်

### ACC-19 · Delete an address
**လိပ်စာ ဖျက်ခြင်း**

- **Feature:** Address · **Priority:** Medium · **Type:** Positive
- **Precondition:** Two or more saved addresses
- **ကြိုတင်လိုအပ်ချက်:** လိပ်စာ ၂ ခုနှင့်အထက် ရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open an address<br>2. Tap Delete address<br>3. Confirm Delete | 1. လိပ်စာ ဖွင့်ပါ<br>2. Delete address နှိပ်ပါ<br>3. Delete ဖြင့် အတည်ပြုပါ |

- **Expected:** 'Delete this address?' dialog; after Delete toast 'Address removed'
- **မျှော်မှန်းရလဒ်:** 'Delete this address?' ပေါ်ရမည်၊ Delete ပြီးလျှင် 'Address removed' ပေါ်ရမည်

### ACC-20 · Cannot delete the last address
**နောက်ဆုံးလိပ်စာကို ဖျက်မရခြင်း**

- **Feature:** Address · **Priority:** Medium · **Type:** Negative
- **Precondition:** Only one saved address
- **ကြိုတင်လိုအပ်ချက်:** လိပ်စာ ၁ ခုသာ ရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Delete the only address | 1. တစ်ခုတည်းသော လိပ်စာကို ဖျက်ပါ |

- **Expected:** Error 'Keep at least one saved address.'; address remains
- **မျှော်မှန်းရလဒ်:** 'Keep at least one saved address.' ပေါ်ပြီး လိပ်စာ ကျန်နေရမည်

### ACC-21 · Maximum 10 addresses
**လိပ်စာ အများဆုံး ၁၀ ခု**

- **Feature:** Address · **Priority:** Low · **Type:** Edge
- **Precondition:** 10 saved addresses
- **ကြိုတင်လိုအပ်ချက်:** လိပ်စာ ၁၀ ခု ရှိပြီး

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Try to add an 11th address | 1. ၁၁ ခုမြောက် ထည့်ကြည့်ပါ |

- **Expected:** Message 'You can save up to 10 addresses. Remove one to add another.'
- **မျှော်မှန်းရလဒ်:** 'You can save up to 10 addresses. Remove one to add another.' ပြရမည်

### ACC-22 · Default address
**Default လိပ်စာ သတ်မှတ်ခြင်း**

- **Feature:** Address · **Priority:** Medium · **Type:** Positive
- **Precondition:** Two or more addresses
- **ကြိုတင်လိုအပ်ချက်:** လိပ်စာ ၂ ခုနှင့်အထက်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Edit an address, tick 'Use as my default address', save<br>2. Go to checkout (delivery) | 1. လိပ်စာ ပြင်ပြီး 'Use as my default address' ကို အမှန်ခြစ်ကာ သိမ်းပါ<br>2. Checkout (delivery) သို့ သွားပါ |

- **Expected:** That address is marked default and preselected at checkout
- **မျှော်မှန်းရလဒ်:** ထိုလိပ်စာ default ဖြစ်ပြီး Checkout တွင် ကြိုရွေးထားရမည်

### ACC-23 · Set default payment method
**Default ငွေပေးချေမှုနည်းလမ်း သတ်မှတ်ခြင်း**

- **Feature:** Payment · **Priority:** Medium · **Type:** Positive
- **Precondition:** Signed in
- **ကြိုတင်လိုအပ်ချက်:** Login ဝင်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Profile > Payment<br>2. Tap a method (e.g. Pay at pickup)<br>3. Go to checkout | 1. Profile > Payment နှိပ်ပါ<br>2. နည်းလမ်းတစ်ခု နှိပ်ပါ (ဥပမာ Pay at pickup)<br>3. Checkout သို့ သွားပါ |

- **Expected:** 'Default' badge moves to the tapped method; it is preselected at checkout; disabled methods (QR/bank) cannot be chosen
- **မျှော်မှန်းရလဒ်:** နှိပ်သောနည်းလမ်းတွင် 'Default' ပြပြီး Checkout တွင် ကြိုရွေးထားရမည်၊ disabled (QR/bank) ကို ရွေးမရရ

### ACC-24 · Notification switch
**Notification ဖွင့်/ပိတ်ခြင်း**

- **Feature:** Settings · **Priority:** Medium · **Type:** Positive
- **Precondition:** Signed in
- **ကြိုတင်လိုအပ်ချက်:** Login ဝင်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Profile > Notification > turn off<br>2. Restart app<br>3. Turn on again | 1. Profile > Notification > ပိတ်ပါ<br>2. App ပြန်ဖွင့်ပါ<br>3. ပြန်ဖွင့်ပါ |

- **Expected:** Setting persists after restart; order updates/offers pushes follow the setting
- **မျှော်မှန်းရလဒ်:** App ပြန်ဖွင့်လည်း setting မပြောင်းရ၊ push များ setting အတိုင်း လာ/မလာ ဖြစ်ရမည်

### ACC-25 · Appearance: Light / Dark / Same as my phone
**Appearance: Light / Dark / Same as my phone**

- **Feature:** Settings · **Priority:** Low · **Type:** Positive
- **Precondition:** Signed in
- **ကြိုတင်လိုအပ်ချက်:** Login ဝင်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Profile > Appearance<br>2. Select Dark, then Light, then Same as my phone<br>3. Change phone theme | 1. Profile > Appearance နှိပ်ပါ<br>2. Dark၊ Light၊ Same as my phone အလှည့်ကျ ရွေးပါ<br>3. ဖုန်း theme ပြောင်းပါ |

- **Expected:** Theme changes instantly; text readable in both; 'Same as my phone' follows the phone
- **မျှော်မှန်းရလဒ်:** Theme ချက်ချင်း ပြောင်းရမည်၊ စာများ ဖတ်ရလွယ်ရမည်၊ 'Same as my phone' သည် ဖုန်း theme အတိုင်း ဖြစ်ရမည်

### ACC-26 · Language setting
**ဘာသာစကား ရွေးချယ်ခြင်း**

- **Feature:** Settings · **Priority:** Low · **Type:** Positive
- **Precondition:** Signed in
- **ကြိုတင်လိုအပ်ချက်:** Login ဝင်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Profile > Language<br>2. Tap Myanmar | 1. Profile > Language နှိပ်ပါ<br>2. Myanmar နှိပ်ပါ |

- **Expected:** English is selected; Myanmar shows 'Myanmar language coming soon' (update when Myanmar is released)
- **မျှော်မှန်းရလဒ်:** English ရွေးထားရမည်၊ Myanmar နှိပ်လျှင် 'Myanmar language coming soon' ပြရမည် (မြန်မာဘာသာ ထွက်လာလျှင် ပြင်ရန်)

### ACC-27 · About & Legal pages
**About & Legal စာမျက်နှာများ**

- **Feature:** Settings · **Priority:** Low · **Type:** Positive
- **Precondition:** Signed in
- **ကြိုတင်လိုအပ်ချက်:** Login ဝင်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Profile > About & Legal<br>2. Open Terms of Services, Privacy Policy, Return policy | 1. Profile > About & Legal နှိပ်ပါ<br>2. Terms of Services၊ Privacy Policy၊ Return policy ဖွင့်ပါ |

- **Expected:** Each page opens with content; app version shown
- **မျှော်မှန်းရလဒ်:** စာမျက်နှာတိုင်း content ဖြင့်ပွင့်ရမည်၊ app version ပြရမည်

### ACC-28 · Save profile with no internet
**အင်တာနက်မရှိဘဲ Profile သိမ်းခြင်း**

- **Feature:** Error handling · **Priority:** Medium · **Type:** Negative
- **Precondition:** Airplane mode on
- **ကြိုတင်လိုအပ်ချက်:** Airplane mode ဖွင့်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Edit name<br>2. Tap Save Changes | 1. အမည် ပြင်ပါ<br>2. Save Changes နှိပ်ပါ |

- **Expected:** 'Something went wrong. Try again.'; edited text is kept; no crash
- **မျှော်မှန်းရလဒ်:** 'Something went wrong. Try again.' ပေါ်ရမည်၊ ပြင်ထားသောစာ မပျောက်ရ၊ crash မဖြစ်ရ

## Rewards

### RWD-01 · Rewards tab loads
**Rewards tab ပွင့်ခြင်း**

- **Feature:** Rewards home · **Priority:** High · **Type:** Positive
- **Precondition:** Signed in as a real iSure member
- **ကြိုတင်လိုအပ်ချက်:** iSure member အစစ်ဖြင့် Login ဝင်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open Rewards tab | 1. Rewards tab ဖွင့်ပါ |

- **Expected:** Points balance, Featured Picks and rows Discount Coupons, Special Sales, Engraving Service appear in that order
- **မျှော်မှန်းရလဒ်:** Point လက်ကျန်၊ Featured Picks နှင့် Discount Coupons၊ Special Sales၊ Engraving Service အစဉ်လိုက် ပြရမည်

### RWD-02 · Empty reward row
**Reward မရှိသော row**

- **Feature:** Rewards home · **Priority:** Low · **Type:** Edge
- **Precondition:** A section has no rewards
- **ကြိုတင်လိုအပ်ချက်:** Section တစ်ခုတွင် reward မရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open Rewards tab | 1. Rewards tab ဖွင့်ပါ |

- **Expected:** Row shows 'Nothing here right now'
- **မျှော်မှန်းရလဒ်:** 'Nothing here right now' ပြရမည်

### RWD-03 · Reward detail content
**Reward အသေးစိတ် ပြသခြင်း**

- **Feature:** Reward detail · **Priority:** High · **Type:** Positive
- **Precondition:** On Rewards tab
- **ကြိုတင်လိုအပ်ချက်:** Rewards tab တွင်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap any reward card | 1. Reward card တစ်ခု နှိပ်ပါ |

- **Expected:** Shows image, title, points, Description, Terms and Conditions, Available at, expiry date (Myanmar time) and 'Only N left' when stock is low
- **မျှော်မှန်းရလဒ်:** ပုံ၊ ခေါင်းစဉ်၊ Point၊ Description၊ Terms and Conditions၊ Available at၊ သက်တမ်းကုန်ရက် (မြန်မာစံတော်ချိန်) နှင့် stock နည်းလျှင် 'Only N left' ပြရမည်

### RWD-04 · Claim disabled when not eligible
**မထိုက်တန်ပါက Claim နှိပ်မရခြင်း**

- **Feature:** Reward detail · **Priority:** High · **Type:** Negative
- **Precondition:** Reward needs more points / higher tier than member has
- **ကြိုတင်လိုအပ်ချက်:** Member ထက် Point / Tier ပိုလိုသော reward

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open the reward detail | 1. Reward detail ဖွင့်ပါ |

- **Expected:** Claim button disabled and the hint (reason) shown below it
- **မျှော်မှန်းရလဒ်:** Claim ခလုတ် disabled ဖြစ်ပြီး အကြောင်းရင်း (hint) ပြရမည်

### RWD-05 · Claim a coupon-code reward
**Coupon code reward ကို Claim လုပ်ခြင်း**

- **Feature:** Claim - Coupon code · **Priority:** High · **Type:** Positive
- **Precondition:** Enough points; coupon-code reward
- **ကြိုတင်လိုအပ်ချက်:** Point လုံလောက်၊ Coupon code reward

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Claim<br>2. Read the confirm text 'Claim X for N points. You will have …'<br>3. Confirm with your PIN<br>4. Tap Copy code | 1. Claim နှိပ်ပါ<br>2. 'Claim X for N points. You will have …' ကို ဖတ်ပါ<br>3. PIN ဖြင့် အတည်ပြုပါ<br>4. Copy code နှိပ်ပါ |

- **Expected:** 'Reward claimed' with 'Your coupon code'; Copy shows 'Code copied — paste it in the partner app'; balance decreases by exact points
- **မျှော်မှန်းရလဒ်:** 'Reward claimed' နှင့် 'Your coupon code' ပြရမည်၊ Copy နှိပ်လျှင် 'Code copied…' ပေါ်ရမည်၊ Point အတိအကျ လျော့ရမည်

### RWD-06 · Wrong PIN on claim confirmation
**Claim အတည်ပြုစဉ် PIN မှားခြင်း**

- **Feature:** Claim · **Priority:** High · **Type:** Negative
- **Precondition:** Claim confirm sheet open
- **ကြိုတင်လိုအပ်ချက်:** Claim အတည်ပြု sheet ဖွင့်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Enter a wrong PIN<br>2. Tap Confirm | 1. PIN မှား ထည့်ပါ<br>2. Confirm နှိပ်ပါ |

- **Expected:** Error shown; reward not claimed; points unchanged
- **မျှော်မှန်းရလဒ်:** Error ပြရမည်၊ Claim မဖြစ်ရ၊ Point မလျော့ရ

### RWD-07 · Claim at counter by scanning store QR
**ဆိုင် QR စကင်ဖတ်၍ Counter တွင် Claim လုပ်ခြင်း**

- **Feature:** Claim - At counter · **Priority:** High · **Type:** Positive
- **Precondition:** Shop-claim reward; at a store that offers it
- **ကြိုတင်လိုအပ်ချက်:** ဆိုင်တွင် Claim ရသော reward၊ ထို reward ရသောဆိုင်တွင် ရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Claim > Claim at a counter<br>2. Scan to claim (store QR)<br>3. Confirm with your PIN | 1. Claim > Claim at a counter နှိပ်ပါ<br>2. ဆိုင် QR ကို Scan to claim ဖြင့် ဖတ်ပါ<br>3. PIN ဖြင့် အတည်ပြုပါ |

- **Expected:** 'Claimed at the counter' with reference number; points deducted
- **မျှော်မှန်းရလဒ်:** 'Claimed at the counter' နှင့် Ref နံပါတ် ပြရမည်၊ Point လျော့ရမည်

### RWD-08 · Type store code instead of scanning
**Scan မလုပ်ဘဲ ဆိုင်ကုဒ် ရိုက်ထည့်ခြင်း**

- **Feature:** Claim - At counter · **Priority:** Medium · **Type:** Positive
- **Precondition:** Shop-claim reward
- **ကြိုတင်လိုအပ်ချက်:** ဆိုင်တွင် Claim ရသော reward

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Claim at a counter > Type the store code<br>2. Enter e.g. YGN-1<br>3. Tap Check store | 1. Claim at a counter > Type the store code နှိပ်ပါ<br>2. ဥပမာ YGN-1 ထည့်ပါ<br>3. Check store နှိပ်ပါ |

- **Expected:** Valid store is accepted and claim continues; 'Scan the QR instead' switches back
- **မျှော်မှန်းရလဒ်:** ဆိုင်မှန်လျှင် လက်ခံပြီး ဆက်လုပ်နိုင်ရမည်၊ 'Scan the QR instead' ဖြင့် ပြန်ပြောင်းနိုင်ရမည်

### RWD-09 · Store not allowed for this reward
**ဤ reward ကို ထိုဆိုင်တွင် Claim မရခြင်း**

- **Feature:** Claim - At counter · **Priority:** Medium · **Type:** Negative
- **Precondition:** Store code of a shop that does not offer the reward
- **ကြိုတင်လိုအပ်ချက်:** Reward မပေးသောဆိုင်၏ ကုဒ်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Scan / type that store code | 1. ထိုဆိုင်ကုဒ်ကို Scan / ရိုက်ထည့်ပါ |

- **Expected:** Error 'This reward can't be claimed at that store. Scan the QR at a store that offers it.'
- **မျှော်မှန်းရလဒ်:** 'This reward can't be claimed at that store…' error ပြရမည်

### RWD-10 · Camera permission denied for QR
**QR အတွက် Camera ခွင့်ပြုချက် ငြင်းခြင်း**

- **Feature:** Claim - At counter · **Priority:** Low · **Type:** Negative
- **Precondition:** Camera permission off
- **ကြိုတင်လိုအပ်ချက်:** Camera ခွင့်ပြုချက် ပိတ်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Scan to claim | 1. Scan to claim နှိပ်ပါ |

- **Expected:** 'Camera access is off. Allow it in Settings, or type the store code instead.'
- **မျှော်မှန်းရလဒ်:** 'Camera access is off. Allow it in Settings, or type the store code instead.' ပြရမည်

### RWD-11 · Direct claim (collect in store)
**Direct claim (ဆိုင်တွင် လာယူခြင်း)**

- **Feature:** Claim - Collect in store · **Priority:** Medium · **Type:** Positive
- **Precondition:** Reward supports direct claim
- **ကြိုတင်လိုအပ်ချက်:** Direct claim ရသော reward

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Claim > Collect in store<br>2. Confirm with PIN | 1. Claim > Collect in store နှိပ်ပါ<br>2. PIN ဖြင့် အတည်ပြုပါ |

- **Expected:** Success shows 'Reserved for 14 days' and Ref. number
- **မျှော်မှန်းရလဒ်:** 'Reserved for 14 days' နှင့် Ref. နံပါတ် ပြရမည်

### RWD-12 · Claim with delivery to address
**လိပ်စာသို့ ပို့ဆောင်ရန် Claim လုပ်ခြင်း**

- **Feature:** Claim - Delivery · **Priority:** Medium · **Type:** Positive
- **Precondition:** Reward supports delivery; member has an address
- **ကြိုတင်လိုအပ်ချက်:** Delivery ရသော reward၊ လိပ်စာရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Claim > Deliver to me<br>2. Choose an address > Deliver here<br>3. Confirm with PIN | 1. Claim > Deliver to me နှိပ်ပါ<br>2. လိပ်စာရွေး > Deliver here နှိပ်ပါ<br>3. PIN ဖြင့် အတည်ပြုပါ |

- **Expected:** Success 'On its way to you' with the chosen address
- **မျှော်မှန်းရလဒ်:** ရွေးထားသောလိပ်စာနှင့်အတူ 'On its way to you' ပြရမည်

### RWD-13 · Delivery claim without an address
**လိပ်စာမရှိဘဲ Delivery Claim လုပ်ခြင်း**

- **Feature:** Claim - Delivery · **Priority:** Medium · **Type:** Negative
- **Precondition:** No saved address
- **ကြိုတင်လိုအပ်ချက်:** လိပ်စာ မရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Claim > Deliver to me | 1. Claim > Deliver to me နှိပ်ပါ |

- **Expected:** User is asked to add an address ('Choose a delivery address…'); claim not sent
- **မျှော်မှန်းရလဒ်:** လိပ်စာထည့်ရန် တောင်းရမည်၊ Claim မပို့ရ

### RWD-14 · Insufficient points
**Point မလုံလောက်ခြင်း**

- **Feature:** Claim · **Priority:** High · **Type:** Negative
- **Precondition:** Balance lower than reward points (e.g. spent on another device)
- **ကြိုတင်လိုအပ်ချက်:** Point လက်ကျန် reward ထက်နည်း (ဥပမာ အခြားစက်တွင် သုံးပြီး)

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Claim the reward | 1. Reward ကို Claim လုပ်ပါ |

- **Expected:** Error 'You don't have enough points for this.'; no points deducted
- **မျှော်မှန်းရလဒ်:** 'You don't have enough points for this.' ပြပြီး Point မလျော့ရ

### RWD-15 · Daily points limit exceeded
**တစ်ရက်တာ Point ကန့်သတ်ချက် ကျော်ခြင်း**

- **Feature:** Claim · **Priority:** Medium · **Type:** Negative
- **Precondition:** Member near the daily limit
- **ကြိုတင်လိုအပ်ချက်:** တစ်ရက်ကန့်သတ်ချက် နီးပါး သုံးပြီး

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Claim a reward over the limit | 1. ကန့်သတ်ချက်ကျော်သော reward ကို Claim လုပ်ပါ |

- **Expected:** Error 'That's over your daily points limit. Over by N points.'
- **မျှော်မှန်းရလဒ်:** 'That's over your daily points limit. Over by N points.' ပြရမည်

### RWD-16 · Reward unavailable
**Reward မရနိုင်တော့ခြင်း**

- **Feature:** Claim · **Priority:** Medium · **Type:** Negative
- **Precondition:** Reward expired / out of stock / already claimed / above club level
- **ကြိုတင်လိုအပ်ချက်:** Reward သက်တမ်းကုန် / ကုန်သွား / Claim ပြီး / Level မမီ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Claim the reward | 1. Reward ကို Claim လုပ်ပါ |

- **Expected:** Clear error with the reason; points unchanged
- **မျှော်မှန်းရလဒ်:** အကြောင်းရင်းပါသော error ပြပြီး Point မလျော့ရ

### RWD-17 · Double tap / retry does not double-charge
**နှစ်ခါနှိပ် / ပြန်ကြိုးစားလျှင် Point နှစ်ခါ မဖြတ်ခြင်း**

- **Feature:** Claim · **Priority:** High · **Type:** Edge
- **Precondition:** Slow network
- **ကြိုတင်လိုအပ်ချက်:** Network နှေး

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Confirm twice quickly, or lose network after Confirm and retry | 1. Confirm ကို မြန်မြန် နှစ်ခါနှိပ်ပါ (သို့) Confirm ပြီး network ပြတ်ကာ ပြန်ကြိုးစားပါ |

- **Expected:** Only one claim is created; points deducted once
- **မျှော်မှန်းရလဒ်:** Claim တစ်ခုသာ ဖြစ်ပြီး Point တစ်ကြိမ်သာ လျော့ရမည်

### RWD-18 · Birthday treat only in birthday month
**မွေးလတွင်သာ Birthday treat ပြခြင်း**

- **Feature:** Rewards home · **Priority:** Low · **Type:** Edge
- **Precondition:** Birthday set to current month (and another month for compare)
- **ကြိုတင်လိုအပ်ချက်:** မွေးနေ့ကို ယခုလ (နှိုင်းယှဉ်ရန် အခြားလ) သတ်မှတ်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open Rewards tab | 1. Rewards tab ဖွင့်ပါ |

- **Expected:** 'Birthday treat' card visible only in the birthday month
- **မျှော်မှန်းရလဒ်:** 'Birthday treat' card ကို မွေးလတွင်သာ မြင်ရမည်

### RWD-19 · Member coupons list and copy
**Member coupon စာရင်းနှင့် Copy လုပ်ခြင်း**

- **Feature:** Member coupons · **Priority:** Medium · **Type:** Positive
- **Precondition:** Member has tier coupons
- **ကြိုတင်လိုအပ်ချက်:** Tier coupon ရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Rewards > Member coupon codes<br>2. Tap Copy on a coupon | 1. Rewards > Member coupon codes နှိပ်ပါ<br>2. Coupon တစ်ခုတွင် Copy နှိပ်ပါ |

- **Expected:** Coupons listed; toast 'Coupon CODE copied — use it at checkout'; clipboard has the code
- **မျှော်မှန်းရလဒ်:** Coupon များ ပြရမည်၊ 'Coupon CODE copied — use it at checkout' ပေါ်ပြီး clipboard တွင် ကုဒ်ရှိရမည်

### RWD-20 · No member coupons
**Member coupon မရှိခြင်း**

- **Feature:** Member coupons · **Priority:** Low · **Type:** Edge
- **Precondition:** Member has no tier coupons
- **ကြိုတင်လိုအပ်ချက်:** Tier coupon မရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open Member coupon codes | 1. Member coupon codes ဖွင့်ပါ |

- **Expected:** 'No member coupons yet' / 'Coupons for your tier will show up here'
- **မျှော်မှန်းရလဒ်:** 'No member coupons yet' ပြရမည်

### RWD-21 · Member coupon detail
**Member coupon အသေးစိတ်**

- **Feature:** Member coupons · **Priority:** Low · **Type:** Positive
- **Precondition:** Member has tier coupons
- **ကြိုတင်လိုအပ်ချက်:** Tier coupon ရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap a coupon | 1. Coupon တစ်ခု နှိပ်ပါ |

- **Expected:** Shows code, How to use, Where to use, Terms
- **မျှော်မှန်းရလဒ်:** ကုဒ်၊ How to use၊ Where to use၊ Terms ပြရမည်

### RWD-22 · Open Tier benefits
**Tier benefits ဖွင့်ခြင်း**

- **Feature:** Tier benefits · **Priority:** Low · **Type:** Positive
- **Precondition:** Signed in
- **ကြိုတင်လိုအပ်ချက်:** Login ဝင်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Rewards > Tier benefits | 1. Rewards > Tier benefits နှိပ်ပါ |

- **Expected:** Current tier highlighted with its benefits
- **မျှော်မှန်းရလဒ်:** လက်ရှိ Tier နှင့် အကျိုးခံစားခွင့်များ ပြရမည်

### RWD-23 · Claim appears in point history
**Claim လုပ်ထားမှုကို Point history တွင် မြင်ရခြင်း**

- **Feature:** Points · **Priority:** Medium · **Type:** Positive
- **Precondition:** A reward was just claimed
- **ကြိုတင်လိုအပ်ချက်:** Reward Claim ပြီးခါစ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Rewards > Point Detail > View Point History | 1. Rewards > Point Detail > View Point History နှိပ်ပါ |

- **Expected:** New deduction transaction with correct points and date; notification received
- **မျှော်မှန်းရလဒ်:** Point နှင့် ရက်စွဲ မှန်ကန်သော transaction အသစ် ပြရမည်၊ Notification ရရမည်

### RWD-24 · Development (non-iSure) account
**iSure မဟုတ်သော Dev အကောင့်**

- **Feature:** Error handling · **Priority:** Low · **Type:** Negative
- **Precondition:** Signed in with dev login
- **ကြိုတင်လိုအပ်ချက်:** Dev login ဖြင့် ဝင်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open Rewards tab | 1. Rewards tab ဖွင့်ပါ |

- **Expected:** Message that loyalty isn't available for a Development sign-in; no crash
- **မျှော်မှန်းရလဒ်:** Dev sign-in တွင် loyalty မရကြောင်း message ပြရမည်၊ crash မဖြစ်ရ

## Orders

### ORD-01 · Orders tab and filters
**Orders tab နှင့် Filter များ**

- **Feature:** Order list · **Priority:** High · **Type:** Positive
- **Precondition:** Member has fulfilled and unfulfilled orders
- **ကြိုတင်လိုအပ်ချက်:** ပြီးဆုံး/မပြီးဆုံးသေးသော Order များ ရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open Orders tab<br>2. Switch All / Unfulfilled / Fulfilled / Home Setup | 1. Orders tab ဖွင့်ပါ<br>2. All / Unfulfilled / Fulfilled / Home Setup ပြောင်းကြည့်ပါ |

- **Expected:** Default All; Unfulfilled shows only open orders; Fulfilled only delivered/collected
- **မျှော်မှန်းရလဒ်:** All က default ဖြစ်ရမည်၊ Unfulfilled တွင် မပြီးသေးသော၊ Fulfilled တွင် ပို့ပြီး/ယူပြီးသော order များသာ ပြရမည်

### ORD-02 · Order card information
**Order card အချက်အလက်**

- **Feature:** Order list · **Priority:** Medium · **Type:** Positive
- **Precondition:** Member has orders
- **ကြိုတင်လိုအပ်ချက်:** Order ရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Look at an order card | 1. Order card ကို ကြည့်ပါ |

- **Expected:** Order number (APP-26-xxxx), date in Myanmar time (UTC+06:30), items, total (MMK from API) and status are correct
- **မျှော်မှန်းရလဒ်:** Order နံပါတ် (APP-26-xxxx)၊ မြန်မာစံတော်ချိန်ဖြင့် ရက်စွဲ၊ ပစ္စည်း၊ စုစုပေါင်း (MMK) နှင့် status မှန်ရမည်

### ORD-03 · No orders
**Order မရှိခြင်း**

- **Feature:** Order list · **Priority:** Low · **Type:** Edge
- **Precondition:** New member without orders
- **ကြိုတင်လိုအပ်ချက်:** Order မရှိသေးသော member

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open Orders tab | 1. Orders tab ဖွင့်ပါ |

- **Expected:** 'No orders here' / 'Orders you place will show up in this list'
- **မျှော်မှန်းရလဒ်:** 'No orders here' / 'Orders you place will show up in this list' ပြရမည်

### ORD-04 · Load more orders on scroll
**Scroll လုပ်လျှင် Order များ ထပ်တက်ခြင်း**

- **Feature:** Order list · **Priority:** Low · **Type:** Edge
- **Precondition:** Member has many orders (more than one page)
- **ကြိုတင်လိုအပ်ချက်:** Order များစွာ ရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Scroll to the bottom | 1. အောက်ဆုံးထိ Scroll လုပ်ပါ |

- **Expected:** Next page loads; no duplicates; stops at last page
- **မျှော်မှန်းရလဒ်:** နောက်စာမျက်နှာ တက်ရမည်၊ ထပ်နေခြင်း မရှိရ၊ နောက်ဆုံးတွင် ရပ်ရမည်

### ORD-05 · New order appears after checkout
**Order တင်ပြီးနောက် စာရင်းတွင် ပေါ်ခြင်း**

- **Feature:** Order list · **Priority:** High · **Type:** Positive
- **Precondition:** Place an order (COD / pay at pickup)
- **ကြိုတင်လိုအပ်ချက်:** Order တစ်ခု တင်ပါ (COD / Pay at pickup)

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Track order on confirmation<br>2. Open Orders > Unfulfilled | 1. Confirmation တွင် Track order နှိပ်ပါ<br>2. Orders > Unfulfilled ဖွင့်ပါ |

- **Expected:** New order is at the top with same number and total as confirmation
- **မျှော်မှန်းရလဒ်:** Order အသစ်သည် အပေါ်ဆုံးတွင် confirmation အတိုင်း နံပါတ်နှင့် စုစုပေါင်း ပြရမည်

### ORD-06 · Order detail content (delivery)
**Order အသေးစိတ် (Delivery)**

- **Feature:** Order detail · **Priority:** High · **Type:** Positive
- **Precondition:** A delivery order exists
- **ကြိုတင်လိုအပ်ချက်:** Delivery order ရှိ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap the order | 1. Order ကို နှိပ်ပါ |

- **Expected:** Shows status steps, items 'Qty N · price each', Deliver to, Payment method, Payment status, totals exactly as API (no app math)
- **မျှော်မှန်းရလဒ်:** Status အဆင့်များ၊ 'Qty N · price each'၊ Deliver to၊ Payment method၊ Payment status နှင့် စုစုပေါင်းများ API အတိုင်း ပြရမည်

### ORD-07 · Order detail (pick up)
**Order အသေးစိတ် (ဆိုင်တွင် လာယူ)**

- **Feature:** Order detail · **Priority:** Medium · **Type:** Positive
- **Precondition:** A pay-at-pickup order
- **ကြိုတင်လိုအပ်ချက်:** Pay at pickup order

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open the order | 1. Order ကို ဖွင့်ပါ |

- **Expected:** Shows 'Pick up at' store and Confirmation number
- **မျှော်မှန်းရလဒ်:** 'Pick up at' ဆိုင်နှင့် Confirmation number ပြရမည်

### ORD-08 · Track order
**Order ခြေရာခံခြင်း**

- **Feature:** Tracking · **Priority:** High · **Type:** Positive
- **Precondition:** Unfulfilled delivery order
- **ကြိုတင်လိုအပ်ချက်:** မပြီးသေးသော Delivery order

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open order > Track Order | 1. Order > Track Order နှိပ်ပါ |

- **Expected:** Tracking steps and 'Estimated arrival' show; no live map
- **မျှော်မှန်းရလဒ်:** Tracking အဆင့်များ နှင့် 'Estimated arrival' ပြရမည်၊ Live map မပါရ

### ORD-09 · Call / Text courier
**Courier ကို ဖုန်းခေါ် / စာပို့ခြင်း**

- **Feature:** Tracking · **Priority:** Medium · **Type:** Positive
- **Precondition:** Order is out for delivery
- **ကြိုတင်လိုအပ်ချက်:** Order ပို့ဆောင်နေဆဲ

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Call<br>2. Tap Text | 1. Call နှိပ်ပါ<br>2. Text နှိပ်ပါ |

- **Expected:** Phone dialer / SMS app opens with courier number; buttons hidden when not out for delivery
- **မျှော်မှန်းရလဒ်:** Courier နံပါတ်ဖြင့် Dialer / SMS app ပွင့်ရမည်၊ ပို့ဆောင်နေခြင်း မဟုတ်လျှင် ခလုတ် မပြရ

### ORD-10 · Give feedback on a delivered order
**ပို့ပြီးသော Order အတွက် Feedback ပေးခြင်း**

- **Feature:** Feedback · **Priority:** High · **Type:** Positive
- **Precondition:** Delivered / collected order not yet rated
- **ကြိုတင်လိုအပ်ချက်:** ပို့ပြီး/ယူပြီး၊ Rating မပေးရသေးသော Order

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open order > Give Feedback<br>2. Pick 1–5 stars, write a comment<br>3. Tap Submit feedback | 1. Order > Give Feedback နှိပ်ပါ<br>2. ကြယ် ၁–၅ ရွေး၊ မှတ်ချက်ရေးပါ<br>3. Submit feedback နှိပ်ပါ |

- **Expected:** Success; Give Feedback disappears (rated once); review shows on the product
- **မျှော်မှန်းရလဒ်:** အောင်မြင်ရမည်၊ Give Feedback ပျောက်ရမည် (တစ်ကြိမ်သာ)၊ Product တွင် review ပေါ်ရမည်

### ORD-11 · Feedback not available for unfulfilled order
**မပြီးသေးသော Order တွင် Feedback မပေးနိုင်ခြင်း**

- **Feature:** Feedback · **Priority:** Medium · **Type:** Negative
- **Precondition:** Unfulfilled order
- **ကြိုတင်လိုအပ်ချက်:** မပြီးသေးသော Order

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open the order | 1. Order ကို ဖွင့်ပါ |

- **Expected:** Give Feedback button is not shown
- **မျှော်မှန်းရလဒ်:** Give Feedback ခလုတ် မပြရ

### ORD-12 · Feedback without stars / too long
**ကြယ်မရွေးဘဲ / စာရှည်လွန်းသော Feedback**

- **Feature:** Feedback · **Priority:** Medium · **Type:** Negative
- **Precondition:** Feedback form open
- **ကြိုတင်လိုအပ်ချက်:** Feedback form ဖွင့်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Submit with no stars<br>2. Enter more than 1,000 characters and submit | 1. ကြယ်မရွေးဘဲ Submit လုပ်ပါ<br>2. စာလုံး ၁,၀၀၀ ကျော် ရေးပြီး Submit လုပ်ပါ |

- **Expected:** Submit disabled or error 'Choose 1 to 5 stars. Reviews can be up to 1,000 characters.'
- **မျှော်မှန်းရလဒ်:** Submit နှိပ်မရ (သို့) 'Choose 1 to 5 stars. Reviews can be up to 1,000 characters.' ပြရမည်

### ORD-13 · Home Setup visits list
**Home Setup visit စာရင်း**

- **Feature:** Home Setup · **Priority:** Medium · **Type:** Positive
- **Precondition:** Member booked a home setup visit
- **ကြိုတင်လိုအပ်ချက်:** Home setup visit ချိန်းထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Orders > Home Setup | 1. Orders > Home Setup နှိပ်ပါ |

- **Expected:** Visit card shows Order #, When, Address; 'View order' opens the order; empty state 'No home setup visits'
- **မျှော်မှန်းရလဒ်:** Order #၊ When၊ Address ပြရမည်၊ 'View order' ဖြင့် order ဖွင့်နိုင်ရမည်၊ မရှိလျှင် 'No home setup visits' ပြရမည်

### ORD-14 · Cancel a home setup visit
**Home setup visit ပယ်ဖျက်ခြင်း**

- **Feature:** Home Setup · **Priority:** Medium · **Type:** Positive
- **Precondition:** Visit more than 12 hours away
- **ကြိုတင်လိုအပ်ချက်:** Visit အချိန်မှ ၁၂ နာရီထက်ပို ကျန်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap Cancel visit<br>2. Tap Keep visit (dialog closes)<br>3. Tap Cancel visit again and confirm | 1. Cancel visit နှိပ်ပါ<br>2. Keep visit နှိပ်ပါ (dialog ပိတ်)<br>3. Cancel visit ထပ်နှိပ်ပြီး အတည်ပြုပါ |

- **Expected:** 'Cancel this visit?' dialog; Keep visit does nothing; confirm shows 'Home visit cancelled'
- **မျှော်မှန်းရလဒ်:** 'Cancel this visit?' ပေါ်ရမည်၊ Keep visit ဆိုလျှင် မပြောင်းရ၊ အတည်ပြုလျှင် 'Home visit cancelled' ပြရမည်

### ORD-15 · Cancel visit within 12 hours
**၁၂ နာရီအတွင်း Visit ပယ်ဖျက်ခြင်း**

- **Feature:** Home Setup · **Priority:** Medium · **Type:** Negative
- **Precondition:** Visit less than 12 hours away
- **ကြိုတင်လိုအပ်ချက်:** Visit အချိန်မှ ၁၂ နာရီအောက် ကျန်

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Try to cancel the visit | 1. Visit ကို ပယ်ဖျက်ကြည့်ပါ |

- **Expected:** Not allowed: 'This visit can't be changed any more. Call the store to rearrange it.'
- **မျှော်မှန်းရလဒ်:** 'This visit can't be changed any more. Call the store to rearrange it.' ပြပြီး ပယ်ဖျက်မရရ

### ORD-16 · Order notification opens order detail
**Order notification နှိပ်လျှင် Order detail ပွင့်ခြင်း**

- **Feature:** Notifications · **Priority:** Medium · **Type:** Positive
- **Precondition:** Order status changed
- **ကြိုတင်လိုအပ်ချက်:** Order status ပြောင်းသွား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Tap the order notification (push or Notifications list) | 1. Order notification ကို နှိပ်ပါ |

- **Expected:** Correct order detail opens with updated status
- **မျှော်မှန်းရလဒ်:** Status အသစ်ဖြင့် သက်ဆိုင်ရာ Order detail ပွင့်ရမည်

### ORD-17 · Order not on this account
**ဤအကောင့်၏ Order မဟုတ်ခြင်း**

- **Feature:** Order detail · **Priority:** Low · **Type:** Negative
- **Precondition:** Link to another member's order number
- **ကြိုတင်လိုအပ်ချက်:** အခြား member ၏ Order နံပါတ် link

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open the link | 1. Link ကို ဖွင့်ပါ |

- **Expected:** 'We couldn't find that order on your account.'
- **မျှော်မှန်းရလဒ်:** 'We couldn't find that order on your account.' ပြရမည်

### ORD-18 · Tablet / foldable two-pane
**Tablet / Foldable တွင် Two-pane ပြခြင်း**

- **Feature:** Layout · **Priority:** Low · **Type:** UI
- **Precondition:** Tablet or unfolded foldable (width ≥ 600)
- **ကြိုတင်လိုအပ်ချက်:** Tablet သို့မဟုတ် ဖြန့်ထားသော foldable

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open Orders tab<br>2. Select an order<br>3. Rotate device | 1. Orders tab ဖွင့်ပါ<br>2. Order ရွေးပါ<br>3. စက်ကို လှည့်ပါ |

- **Expected:** List left, detail right ('Select an order' before choosing); nothing placed across the hinge
- **မျှော်မှန်းရလဒ်:** ဘယ်ဘက်တွင် စာရင်း၊ ညာဘက်တွင် အသေးစိတ် ('Select an order') ပြရမည်၊ hinge ပေါ်တွင် content မထားရ

### ORD-19 · Orders with no internet
**အင်တာနက်မရှိဘဲ Orders ဖွင့်ခြင်း**

- **Feature:** Error handling · **Priority:** Medium · **Type:** Negative
- **Precondition:** Airplane mode on
- **ကြိုတင်လိုအပ်ချက်:** Airplane mode ဖွင့်ထား

| Steps (EN) | အဆင့်များ (MY) |
|---|---|
| 1. Open Orders tab<br>2. Turn network on, tap Try again | 1. Orders tab ဖွင့်ပါ<br>2. Network ပြန်ဖွင့်ပြီး Try again နှိပ်ပါ |

- **Expected:** Error with Try again; list loads after retry; no crash
- **မျှော်မှန်းရလဒ်:** Try again ပါသော error ပြရမည်၊ ပြန်ကြိုးစားလျှင် စာရင်းတက်ရမည်
