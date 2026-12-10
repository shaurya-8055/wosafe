import 'package:flutter/material.dart';

import '../theme.dart';

/// Category name -> (pastel tint, deep accent). Order here is chip order.
const blogCategories = <String, (Color, Color)>{
  'Travel safety': (W.sky, W.skyDeep),
  'Online safety': (W.lavender, W.lavenderDeep),
  'At work & campus': (W.butter, W.butterDeep),
  'Know your rights': (W.peach, W.peachDeep),
  'Self-care & support': (W.mint, W.mintDeep),
  'Using wosafe': (W.blush, W.coral),
};

class BlogPost {
  final String id, title, summary, category, body;
  const BlogPost({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.body,
  });

  Color get tint => blogCategories[category]!.$1;
  Color get accent => blogCategories[category]!.$2;
  int get words => body.trim().split(RegExp(r'\s+')).length;
  int get minutes => (words / 200).ceil();
}

/// Written by the wosafe team. Ships inside the app; there is no backend.
const blogPosts = <BlogPost>[
  // ---------------------------------------------------------------- Using wosafe
  BlogPost(
    id: 'setup-in-five-minutes',
    title: 'Set up wosafe in five minutes',
    summary:
        'Add your contacts, choose a PIN and switch on Safe Shake, so the app is ready before you ever need it.',
    category: 'Using wosafe',
    body: r'''
Most safety tools fail for one simple reason: they were never set up. The middle of a stressful moment is not the time to hunt for permissions or type a phone number. So here is a short checklist you can finish over a cup of chai. Once it is done, you will rarely need to think about it again.

## 1. Add your trusted contacts

Open the Contacts tab and add the people you would want to hear from you in an emergency. Choose people who usually pick up, who live nearby or can act quickly, and who will not panic. Two or three is a good number. When you send an SOS, wosafe texts all of them, so let them know you have added them. A message that says "If you ever get an SOS from me on wosafe, please call me and then check the location link" saves a lot of confusion later.

## 2. Allow the permissions

wosafe asks for SMS, location and, for some features, microphone access. Each one has a job:

- SMS lets the app text your contacts directly, without opening a messaging app.
- Location lets it attach a Google Maps link to where you are.
- Microphone is only used by Scream Alert, and only while you have it switched on.

If you said no to one of these earlier, you can change it in your phone's settings under App info, then Permissions.

## 3. Set a PIN

In Settings you can choose a PIN. Once a PIN is set, an active SOS alert can only be stopped by entering it. This is useful if someone takes your phone and tries to cancel the alert. Pick something you will remember under stress, and do not reuse your bank PIN.

## 4. Decide about Safe Shake

Safe Shake lets you send an SOS by shaking your phone firmly three times while wosafe is open. Some people love it; others find it triggers when they are running for a bus. Try it once at home with a friend as your contact, and then decide whether to leave it on. You can switch it on or off in Settings at any time.

## 5. Do a test run

Tell one contact you are testing, then press SOS. Check that they received the text and that the location link opens in Maps. If it did not arrive, check your SMS balance and signal, and make sure the number was saved with the right digits.

## One honest note

wosafe's alerts work while the app is open on your phone. If you are heading somewhere you feel unsure about, open wosafe before you leave and keep it running. That small habit is what makes everything else in the app useful.
''',
  ),
  BlogPost(
    id: 'what-happens-when-you-press-sos',
    title: 'What actually happens when you press SOS',
    summary:
        'A plain walk-through of the SOS button, shake to alert, and how the PIN stops an alert.',
    category: 'Using wosafe',
    body: r'''
It helps to know exactly what a button does before you rely on it. Here is what happens, step by step, when you send an SOS from wosafe.

## The text message

When you press the SOS button, wosafe sends a text message to every contact you have saved in the Contacts tab. The message says you need help and includes a Google Maps link to your current location. Your contacts do not need to have wosafe installed. Any phone that can receive an SMS and open a link will work.

The app tries to get a fresh location from your phone's GPS. If that is slow or switched off, it falls back to the last location your phone knew, so a message still goes out. That last-known location may be a little out of date, which is one more reason to keep location switched on when you are travelling.

After sending, wosafe shows a short note telling you how many contacts it reached. If a message did not go through, the note will say so. The most common reasons are weak signal or no SMS balance on your plan.

## Shake to send

If you have Safe Shake switched on in Settings, shaking your phone firmly three times sends the same SOS. The phone vibrates so you know it worked. This can be handy when you cannot look at the screen. It only works while wosafe is open.

## Stopping an alert

Once an alert is active, the SOS button changes to a stop button. If you have set a PIN in Settings, wosafe will ask for it before the alert is cancelled. If you have not set a PIN, tapping stop cancels it straight away. Setting a PIN means that only you can call off an alert.

## What it does not do

We want to be clear about the limits, because trust matters more than promises:

- wosafe does not call the police for you. If you are in immediate danger and can make a call, dial 112.
- The alerts work while the app is open. If wosafe is closed, shaking the phone will not send anything.
- It relies on your phone's SMS and location services, so signal and battery matter.

## A small habit that helps

Agree with your contacts on what they should do when they get your SOS. For example: call you first; if you do not answer, call another contact on the list; if they still cannot reach you, go to the location or call 112 and share the link. A plan made on a calm day makes a real difference on a hard one.
''',
  ),
  BlogPost(
    id: 'get-home-safe-and-scream-alert',
    title: 'Get Home Safe and Scream Alert, explained',
    summary:
        'Two features that keep someone in the loop while you travel, and what you should know before you switch them on.',
    category: 'Using wosafe',
    body: r'''
Some days you do not need an alarm. You just want someone to know where you are until you reach home. That is what Get Home Safe is for. Scream Alert is its louder cousin, for moments when you may not be able to reach your phone at all.

## Get Home Safe

When you switch on Get Home Safe, you pick one contact from your list. wosafe texts them your location straight away and then again every 15 minutes, for as long as the feature is on and the app is open. When you reach home, switch it off and the messages stop.

It works well for:

- the walk or ride home after a late class or shift
- a long cab journey through an unfamiliar area
- the first time you visit a new place, or meet someone new

A good tip is to tell the person you pick what to expect. Something like "I will share my location every 15 minutes until I am home; if the updates stop and you cannot reach me, please call" turns a stream of links into a real safety net.

Because messages go out every 15 minutes, keep an eye on your SMS balance on longer trips.

## Scream Alert

Scream Alert listens through your phone's microphone while you have it switched on. If it hears a very loud sound, such as a scream, it texts your saved contacts an SOS with your location. You do not need to touch the phone.

A few honest points:

- It listens only while wosafe is open and the switch is on. It is not running in the background when the app is closed.
- It reacts to loudness, not to words. A very loud concert, a pressure cooker whistle next to the phone or a shouting match on television could set it off. Use it when you are on the move, and switch it off at a party or at home.
- It needs microphone permission. wosafe does not record or store what it hears.

## Which one should you use?

They work well together. Get Home Safe keeps one person quietly updated. Scream Alert is there in case something sudden happens and your hands are not free. Many people turn on both for a late journey and switch both off when they arrive.

## Remember

Neither feature replaces a call for help. If you are in danger and can make a call, 112 connects you to emergency services anywhere in India. Think of wosafe as a way to make sure the people who care about you know where you are.
''',
  ),
  BlogPost(
    id: 'quiet-tools-in-wosafe',
    title: 'The quieter tools in wosafe',
    summary:
        'Fake call, danger siren, spy-camera check, helplines and nearby places: what each one is good for.',
    category: 'Using wosafe',
    body: r'''
SOS gets most of the attention, but many everyday moments call for something smaller. Here is a tour of the other tools in wosafe and when you might reach for each one.

## Fake incoming call

Stuck in a conversation that is making you uncomfortable? A fake call makes your phone ring like a real incoming call, so you have a polite reason to step away. It works well with a pushy salesperson, an awkward date or a stranger at a bus stop who will not take the hint. You do not owe anyone an explanation, but a ringing phone can make leaving easier.

## Danger siren

The siren plays a loud alarm from your phone's speaker. Noise draws attention, and attention is often what makes someone back off. Turn your volume up first, because the siren plays at whatever volume your phone is set to. Tap again to stop it.

## Spy-camera check

Some hidden cameras contain magnets or electronic parts that disturb the magnetic field around them. wosafe uses your phone's magnetometer, the sensor behind your compass app, to notice these changes when you move the phone slowly near an object. Please treat it as a rough hint, not a guarantee. Metal furniture, speakers and wiring can also change the reading, and some cameras will not show up at all. If something looks off, look closely, check for small holes or lenses, and trust what your eyes tell you as well.

## One-tap helplines

wosafe keeps important numbers one tap away, so you do not need to remember them in a hurry:

- 112 for national emergency
- 100 for police
- 1091 and 181 for women's helplines (181 is available in many states)
- 102 and 108 for ambulance
- 1930 for cyber crime

## Nearby places

wosafe can open Google Maps showing police stations, hospitals and pharmacies near you. This is useful when you are new to an area, or when you need medicine late at night and want to see what is closest. Maps shows opening hours for many places, so check them before you set off.

## Swipe to call NCW

The swipe button calls the National Commission for Women. It is a swipe rather than a tap so it does not happen by accident in your bag.

## Make them yours

The best time to try these tools is on an ordinary day. Trigger a fake call, test the siren at low volume, and run the spy-camera check on your own room so you know what normal readings look like. Familiar tools are much easier to use when your heart is racing.
''',
  ),

  // --------------------------------------------------------------- Travel safety
  BlogPost(
    id: 'late-night-cab-ride',
    title: 'Your late-night cab or auto ride, made calmer',
    summary:
        'Simple checks before, during and after a ride that help you feel more in control.',
    category: 'Travel safety',
    body: r'''
Getting home late is a normal part of life, whether you are coming back from work, a wedding or a film with friends. A few small habits can make the ride feel calmer. None of these are rules. Pick the ones that fit you and your city.

## Before you get in

- Match the car or auto number with the one shown in your app. Check the driver's name and photo too. If anything does not match, it is completely fine to cancel and book another.
- Ask the driver, "Who is this ride for?" instead of saying your name first. The right driver will know.
- Use the app's share-trip option so a friend or family member can follow the route live.
- If you are taking an auto or cab from a stand, many people quietly note or photograph the vehicle number and send it to someone at home.

## During the ride

- Sitting in the back seat, behind the front passenger seat, gives you a little more space and an easy view of the driver and road.
- Keep your phone charged and in your hand rather than at the bottom of your bag.
- Follow the route on your own map. If the driver takes a turn you did not expect, you can ask about it in a calm, firm voice. There are often harmless reasons, like a closed road, but you are allowed to ask.
- A short phone call to someone at home, where you mention your location and when you expect to arrive, signals that someone is waiting for you.
- In wosafe, Get Home Safe can text one contact your location every 15 minutes while the app is open.

## If something feels wrong

Your discomfort is enough of a reason to act. Options include asking to be dropped at a busy, well-lit place such as a petrol pump, a hospital or a large shop, and finishing the trip with another ride. Most ride apps also have an emergency button inside the trip screen. If you feel you are in danger, call 112.

## When you arrive

Ask to be dropped a little before your gate if you prefer the driver not to know your exact house. Send a quick "Reached" to the person who was tracking you. It closes the loop and becomes a habit both of you can rely on.

## A word on guilt

If you cancel a ride because something felt off, you have not been rude or dramatic. You have made a choice about your own safety, and that is always yours to make.
''',
  ),
  BlogPost(
    id: 'solo-train-journeys',
    title: 'Solo train journeys: small habits that help',
    summary:
        'From booking to arrival, practical ideas for travelling alone by train in India.',
    category: 'Travel safety',
    body: r'''
Train journeys can be one of the best parts of travelling in India: the chai, the views, the long conversations. Travelling alone by train is something many women do every day. Here are some small habits that people find useful. Use whichever ones suit your route and comfort.

## While booking

- Many travellers prefer middle or upper berths at night, as they are a little more private than a side lower berth near the door. Others like a lower berth for easy access. There is no single right choice.
- Check your arrival time. If you would reach a station in the middle of the night, consider whether a different train lets you arrive in daylight, or arrange for someone to receive you.
- Send your PNR, train number and coach to a friend or family member.

## On the platform and on board

- Reach the station a little early so you are not rushing through crowds with your bags.
- Keep your ticket, ID and phone in one small pouch you wear on your body.
- A simple chain lock for your luggage lets you sleep more easily.
- Be friendly if you like, but you do not have to share where you are going, where you will stay or who is meeting you. A vague answer like "visiting family" is perfectly fine.
- Accepting food or drinks from strangers is a personal choice. Many people politely decline, and that is never rude.

## If someone bothers you

- Saying "Please stop" loudly and clearly often works, because it draws the attention of other passengers. Most people are willing to help once they notice.
- Families and other women in the coach are often happy to let you sit near them.
- You can tell the travelling ticket examiner (TTE) or the railway police if someone is harassing you.
- In an emergency, 112 works anywhere in India, including on a train.

## Keeping your phone useful

Carry a power bank, as charging points can be busy or not working. Download your route map offline before you leave, because signal can drop between stations. If you use wosafe, opening the app on the last stretch of the journey and switching on Get Home Safe lets one contact see your location every 15 minutes while the app is open.

## Arriving

Check whether your station has a prepaid taxi or auto booth, as these keep a record of the vehicle. If you are booking a cab, wait inside the station or near a busy, lit exit until it arrives. Then send a quick message to say you have reached. That last step is small, but it gives the people who care about you real peace of mind.
''',
  ),
  BlogPost(
    id: 'walking-alone-after-dark',
    title: 'Walking alone after dark',
    summary:
        'Ways to feel more confident on foot at night, without giving up your right to be out.',
    category: 'Travel safety',
    body: r'''
You have every right to walk through your own city at any hour. Advice about night-time safety should never become a reason to stay at home. These ideas are about feeling more prepared and more in control, not about limiting where you go.

## Plan the route, not the fear

- If you have a choice, pick roads that are well lit and have shops, people or traffic, even if they take a few extra minutes.
- On a new route, look at it in Maps before you set out. Street view can show you whether there are footpaths and open shops.
- Note a few safe stopping points along the way: a chemist, a petrol pump, a hospital, a hotel lobby or a 24-hour shop. In wosafe you can open Google Maps to see police stations, hospitals and pharmacies near you.

## Stay aware

- Using earphones is your choice. Some people keep the volume low or use one earbud so they can still hear traffic and footsteps.
- Holding your phone in your hand, ready to call, can feel reassuring.
- Walk with purpose if you can, even if you are unsure of the way. If you need to check directions, step into a shop or a well-lit spot to do it.
- Keep your keys ready as you approach your gate, so you are not searching your bag at the door.

## If you feel followed

Trust that feeling. You do not need proof to act on it. You might:

- cross the road and see if the person also crosses
- walk into the nearest open shop or busy place and wait
- call someone and talk loudly about where you are and that you are nearly there
- head towards a group of people, a security guard or a police booth
- play the danger siren in wosafe to draw attention, or call 112

There is no wrong answer. Do what feels safest in that moment.

## Let someone know

A quick message saying "Walking home now, should be there in 20 minutes" means someone is expecting you. If you have wosafe open, Get Home Safe can text one contact your location every 15 minutes until you switch it off.

## Look after your energy

Being alert all the time is tiring. You do not have to carry that alone. Walking with a colleague part of the way, sharing a ride for the last stretch, or setting up a "text me when you reach" habit with friends spreads the load. Safety is easier when it is shared.
''',
  ),
  BlogPost(
    id: 'new-city-checklist',
    title: 'Travelling to a new city: a calm checklist',
    summary:
        'What to sort out before you go, when you arrive and while you explore somewhere unfamiliar.',
    category: 'Travel safety',
    body: r'''
Exploring a new city, whether for work, study or a holiday, is exciting. A little preparation means you can spend your energy enjoying the place rather than worrying. Here is a checklist you can adapt to your own trip.

## Before you go

- Share your plans with someone you trust: where you are staying, your travel times and any bookings. A shared note or a single message with all the details works well.
- Read recent reviews of where you are staying, looking especially for comments from women who travelled alone. Mentions of the neighbourhood, lighting and staff are useful.
- Save the address of your stay in your phone and on paper, in case your phone dies.
- Remember that 112 is the national emergency number and works anywhere in India. You do not need to look up a local number.
- Download offline maps of the area and save a few key places: your stay, the station or airport, and a hospital nearby.

## When you arrive

- If you can, plan to arrive in daylight. It makes the first trip from the station or airport easier.
- Use prepaid taxi booths or app-based cabs, and check the vehicle number before you get in.
- At your stay, check that the door locks properly. A small rubber door wedge is cheap, light and gives extra peace of mind.
- If the staff ask loudly for your room number in a busy lobby, you can ask them to write it down instead.
- Take a short walk around the area in daylight so you know where the nearest shops, chemist and main road are.

## While you explore

- Ask your hosts, colleagues or hotel staff which areas they would suggest, and which they would avoid at night. Local knowledge is often the best guide.
- Carry a small amount of cash, a charged phone and a power bank.
- It is your choice what you share with people you meet. "I am meeting friends later" is a perfectly good answer to a nosy question.
- Keep a check-in habit with someone at home: a quick message in the morning and one at night.

## With wosafe

Add a contact who will be easy to reach during your trip. On days you are out late, open wosafe and switch on Get Home Safe, which texts that person your location every 15 minutes while the app is open. Remember that wosafe can show nearby police stations, hospitals and pharmacies on Google Maps, which is especially handy in a city you do not know yet.

## Enjoy it

Preparation is not about expecting the worst. It is what lets you relax and say yes to the experiences that make travel worth it.
''',
  ),

  // --------------------------------------------------------------- Online safety
  BlogPost(
    id: 'lock-down-social-media',
    title: 'Lock down your social media in 15 minutes',
    summary:
        'A quick privacy check-up for Instagram, Facebook, WhatsApp and the rest.',
    category: 'Online safety',
    body: r'''
Social media is a big part of how we stay connected, share work and find community. You do not need to delete your accounts to stay safer online. A short privacy check-up, done once or twice a year, goes a long way. Set a timer for 15 minutes and work through this list.

## Who can see you

- Decide whether your accounts should be public or private. Public can be great for work or creative projects. If you prefer a public profile, consider a separate private account for friends and family.
- Look at who follows you. Remove anyone you do not recognise or do not want seeing your posts. On most apps they are not told when you remove them.
- Check your profile photo, bio and highlights. Do they show your school, workplace, home area or daily routine? It is your choice what to keep, but it helps to know what a stranger can learn in a minute.

## Location, quietly

- Turn off location tagging on posts, or add places only after you have left.
- Photos can show more than you intend: the view from your window, your building name, your vehicle number or a school badge.
- Stories that show where you are right now are the ones people most often choose to delay.

## Messages and contact

- On Instagram and Facebook, you can limit who can message you, tag you and mention you.
- On WhatsApp, you can choose who can see your profile photo, last seen, about and status, and who can add you to groups.
- Most apps let you restrict or mute someone, which quietly limits what they can do without them being notified.

## Your logins

- Turn on two-step verification for your email and social accounts. It is one of the most helpful things you can do.
- Use a different password for your email than for anything else, because your email can reset all your other accounts.
- In each app's security settings, look at "where you are logged in" and log out of devices you do not recognise.
- Never share an OTP with anyone, including people who say they are from the app or your bank.

## Your phone itself

A screen lock protects everything else on this list. If other people have used your phone, check for apps you did not install, and review which apps can see your location.

## Make it a habit

Pick a date, maybe your birthday or New Year, and repeat this check every year. Apps change their settings often, and a quick review keeps you in charge of what you share.
''',
  ),
  BlogPost(
    id: 'intimate-images-threat',
    title: 'If someone shares or threatens to share your photos',
    summary:
        'Steps you can take, where to report, and a reminder that this is never your fault.',
    category: 'Online safety',
    body: r'''
If someone has shared private images of you, or is threatening to, the first thing to know is this: it is not your fault. Taking a photo, sending it to someone you trusted, or having it taken without your knowledge does not give anyone the right to misuse it. The person who shares or threatens is the one doing something wrong, and in India this can be a crime.

Here are steps you can take. You can do them in any order, at your own pace, and with someone you trust beside you.

## Keep evidence

It can feel natural to delete everything, but evidence helps any complaint. If you can:

- take screenshots of messages, threats, profiles and posts, making sure the date, time and username are visible
- copy the links to posts or profiles
- note the phone numbers or account names involved

Store these somewhere safe, such as a folder only you can open. If looking at them is too painful, a trusted friend can help you collect them.

## Do not pay or bargain

If someone is demanding money, more photos or anything else, giving in rarely makes the threats stop. It often leads to more demands. You can stop replying. You do not need to explain yourself to them.

## Report it

- You can report cyber crime on the national portal, cybercrime.gov.in, which has a section for crimes against women. You can also call the cyber crime helpline, 1930.
- You can file a complaint at any police station. Under Zero FIR, a station cannot turn you away just because the incident happened elsewhere.
- Report the post or account on the platform itself. Major social media platforms have specific options for reporting intimate images shared without consent, so look for that option rather than a general report.

## Protect your accounts

Change your passwords, turn on two-step verification and log out of devices you do not recognise, in case the person has access to your accounts.

## Get support

You do not have to handle this alone. A friend, family member, counsellor or women's helpline (1091, or 181 in many states) can help you think through your options. Some people want to go to the police straight away; others need time first. Both are valid.

## Be gentle with yourself

Feeling shame, anger, fear or numbness are all common reactions. None of them mean you did something wrong. The responsibility lies entirely with the person who broke your trust, and help is available.
''',
  ),
  BlogPost(
    id: 'spot-scams-fake-profiles',
    title: 'Spotting scams and fake profiles',
    summary:
        'Common tricks used on phones and social media, and how to step away from them.',
    category: 'Online safety',
    body: r'''
Online scams have become very convincing. They use official-looking logos, real-sounding names and a lot of pressure. Falling for one does not mean you were careless; scammers are good at what they do. Knowing the common patterns makes it much easier to pause and step away.

## The warning signs

Most scams share a few features:

- Urgency. "Your account will be blocked in one hour." "Pay now or there will be a case against you." Pressure is designed to stop you thinking.
- A request for an OTP, PIN, password or remote access to your phone. Genuine banks and companies do not ask for these.
- A link or app you are asked to install, especially screen-sharing apps.
- A deal or job offer that seems too good, often with an "advance fee" or "registration charge".
- A request to keep it secret from your family.

## Common types

- KYC or account update calls and messages that ask you to click a link or share an OTP.
- Fake job offers that ask you to pay for training, equipment or registration, or to like and review things for money.
- Calls from people claiming to be from a courier, police, customs or another agency, saying a parcel in your name contains something illegal and demanding payment to settle it. Real agencies do not ask you to pay on a video call.
- Romance or friendship profiles that build trust quickly and then ask for money, gifts or private photos.

## Checking a profile

If someone new reaches out, you can:

- look at when the account was created and whether it has real, varied activity
- do a reverse image search on their photos
- notice whether they avoid video calls or always have an excuse not to meet in a public place
- ask a friend for a second opinion. An outside view often spots what we miss.

## If you think you have been scammed

- If money has left your account, act quickly. Call the cyber crime helpline, 1930, and report on cybercrime.gov.in. Reporting soon can sometimes help stop the money moving further.
- Call your bank on the number printed on your card or on its official website to block cards or accounts.
- Change passwords and turn on two-step verification on your important accounts.
- Keep screenshots of messages and transaction details.

## Talk about it

Scams spread because people feel embarrassed to admit they were targeted. Sharing what happened with friends and family helps them recognise the same trick next time. That is one of the kindest things you can do.
''',
  ),
  BlogPost(
    id: 'harassment-in-your-dms',
    title: 'When harassment lands in your DMs',
    summary:
        'Blocking, documenting and reporting unwanted messages, and taking back your space.',
    category: 'Online safety',
    body: r'''
Unwanted messages, repeated requests, explicit photos you did not ask for, or someone who keeps creating new accounts to reach you: online harassment is draining, and it is not something you have to put up with. Here are some options for taking back your space. Choose what feels right for your situation.

## You do not owe a reply

It can feel polite to respond, explain or soften a "no". You do not have to. Silence is a complete answer. If you do want to reply once, keep it short and clear, for example "Do not contact me again." Then stop engaging.

## Use the tools in the app

- Block stops the person from seeing your profile or messaging you.
- Restrict or mute, available in several apps, quietly limits them without notifying them. This can be useful if you are worried about how they will react to a block.
- Limit who can message you, tag you or comment on your posts to people you follow.
- Filter or hide words and phrases in comments and message requests.
- Report the account. Platforms take patterns of harassment more seriously when several reports are made, so friends can report too.

## Keep a record

Before blocking, you may want to take screenshots showing the messages, the username or profile, and the date and time. If the person keeps making new accounts, record each one. A simple note with dates helps show a pattern if you decide to report it later.

## When it goes further

If messages include threats, sexual content, attempts to blackmail you, or the person is tracking where you go, it may be a crime. You can:

- report on cybercrime.gov.in, which has a section for crimes against women, or call 1930
- file a complaint at a police station. Under Zero FIR, any station can register it
- call a women's helpline, 1091, or 181 in many states, to talk through your options

If you ever feel you are in physical danger, call 112.

## Look after your accounts

Sometimes harassers know personal details because they have access to an old login or a shared device. Change your passwords, turn on two-step verification, and check which devices are logged in to your accounts.

## Take a break if you need one

Stepping away from an app for a few days, or asking a trusted friend to check your messages for you, is not giving up. It is protecting your peace while you decide what to do next. Online spaces belong to you as much as anyone else.
''',
  ),

  // ------------------------------------------------------------ At work & campus
  BlogPost(
    id: 'posh-act-basics',
    title: 'The POSH Act: what it means at your workplace',
    summary:
        'An introduction to the law against sexual harassment at work and how the complaint process works.',
    category: 'At work & campus',
    body: r'''
The Sexual Harassment of Women at Workplace (Prevention, Prohibition and Redressal) Act, 2013, usually called the POSH Act, exists so that women can work without facing sexual harassment, and so that there is a clear way to complain if it happens. Knowing the basics can make the process feel less intimidating. This is general information, not legal advice, and details can vary with your situation.

## What counts as sexual harassment

The law covers unwelcome behaviour of a sexual nature. This can include physical contact and advances, a demand or request for sexual favours, sexually coloured remarks, showing pornography, and other unwelcome physical, verbal or non-verbal conduct of a sexual nature. It also covers situations where such behaviour is linked to promises or threats about your job, or creates a hostile work environment.

What matters is that the behaviour was unwelcome to you. Intent does not have to be proven for it to be harassment.

## The Internal Committee

Every workplace with 10 or more employees must set up an Internal Committee, often called the IC (earlier known as the ICC). It hears complaints of sexual harassment. The committee should be led by a senior woman employee, at least half of its members should be women, and it should include an external member familiar with women's issues.

Your organisation should tell employees who the IC members are and how to reach them, often on a notice board or the intranet.

## If your workplace is smaller

Where a workplace has fewer than 10 employees, or where the complaint is against the employer, the law provides for a Local Committee set up at the district level. Domestic workers and women in the informal sector can also approach the Local Committee.

## Making a complaint

- Complaints are made in writing to the IC or Local Committee. If you cannot write it yourself, the committee should help you.
- There are time limits for complaints, so it can help to act early. The committee can extend them in some circumstances.
- You can ask for conciliation, but money cannot be the basis of a settlement.
- The law requires the identities and details of the people involved to be kept confidential.
- During the inquiry, you can ask for interim relief, such as a transfer or a change of reporting manager.

## Keeping records

Writing down what happened, when and who was present, and saving messages or emails, can help, whether or not you decide to file a complaint.

## You are not alone

Many people feel worried about being seen as difficult. The law exists precisely because speaking up should never cost you your job or dignity. Retaliation for making a complaint is itself something you can raise. A trusted colleague, mentor or women's helpline (1091, or 181 in many states) can help you think it through.
''',
  ),
  BlogPost(
    id: 'late-shifts-commute',
    title: 'Late shifts and the commute home',
    summary:
        'Practical ideas for night shifts, overtime and late meetings, including what to ask your employer.',
    category: 'At work & campus',
    body: r'''
Hospitals, call centres, tech teams, newsrooms, retail and many other workplaces run late into the night. If your work sometimes keeps you out after dark, a few habits and a couple of conversations with your employer can make the journey home feel much more manageable.

## Ask what your workplace provides

Many employers arrange transport for staff who finish late, especially women. It is worth asking HR or your manager:

- whether there is company transport after a certain hour, and how to book it
- whether security staff can walk you to the cab or parking area
- what the process is if transport does not arrive on time

Rules on night shifts for women differ between states and industries, so ask about your own workplace's policy. Raising a transport concern is a reasonable request, not a complaint.

## In a company cab

- Check the vehicle number and driver details before you get in.
- If you are the last drop, some companies arrange a guard or change the order of drops. You can ask about this.
- Share your trip with someone at home.

## Your own commute

- If you use public transport, keep the last-train or last-bus time handy, and have a backup plan if you miss it.
- Car-pooling or travelling with colleagues heading the same way can make late journeys easier for everyone.
- If you drive or ride, park in a well-lit spot close to the entrance when you arrive for a late shift. Keep your keys ready when you walk to your vehicle.

## Using your phone

Keep your phone charged; a desk charger or power bank helps on long shifts. Opening wosafe before you leave and switching on Get Home Safe texts one chosen contact your location now and every 15 minutes while the app is open. Switch it off when you reach home. If you have Safe Shake on, shaking your phone three times while wosafe is open sends an SOS to all your saved contacts.

## Tired is a safety issue too

Fatigue makes everyone less alert. After a draining shift, taking a cab instead of a long walk, or messaging someone to stay on the phone with you, are good ways to look after yourself.

## If something happens at work

If you face harassment from colleagues, clients or anyone else connected to your work, including during transport arranged by your employer, the POSH Act may apply. Workplaces with 10 or more employees must have an Internal Committee to hear complaints.

You deserve to do your job, whatever the hour, and get home safely afterwards.
''',
  ),
  BlogPost(
    id: 'new-to-college-hostel',
    title: 'New to college or hostel life',
    summary:
        'Settling in safely in a new campus or city, without missing out on the fun.',
    category: 'At work & campus',
    body: r'''
Starting college, especially in a new city or a hostel, brings freedom, new friends and plenty of firsts. It also means learning a new place from scratch. These ideas can help you settle in confidently. Take what is useful and leave the rest.

## In your first week

- Find out where the campus security office, health centre and warden's office are, and save their numbers.
- Ask whether your college has an Internal Committee or anti-harassment cell and how to contact it. Colleges and universities are expected to have a way to handle complaints of sexual harassment.
- Learn the main routes between your room, classes, the library and the gate, in daylight first.
- Save 112, the national emergency number, along with a women's helpline, 1091, or 181 in many states. wosafe keeps these one tap away.

## Your room

- Check that the door and windows lock properly, and report anything broken quickly.
- A small rubber door wedge is useful if you are ever unsure about a lock.
- Be thoughtful about who you give your spare key to.

## Making friends

College is a time to meet people, and most of them will be wonderful. A few habits help:

- Meet new people in public, busy places at first.
- At parties, many people prefer to pour or open their own drinks and keep them in sight. If a friend seems far more affected than they should be, stay with them and get help.
- Agree with friends to arrive together and leave together, and to check in with each other before going off with someone new.
- You can always leave. You do not need a reason.

## Online, too

Your new classmates will find you on social media. Before college starts, it can be worth checking what your profiles show publicly: your hometown, your hostel, your daily routine. Turn on two-step verification on your accounts, and never share an OTP.

## Ragging and harassment

Ragging is banned in Indian colleges and universities. If you face ragging, sexual harassment or bullying, you can report it to your college's anti-ragging committee, the Internal Committee or the authorities. Writing down what happened and when, and saving messages, can help. A trusted senior or faculty member can guide you through the process.

## Look after yourself

Homesickness, pressure and loneliness are common, especially in the first year. Many colleges have counsellors. Reaching out is a strength, not a weakness, and the people at home who love you would want to hear how you are.
''',
  ),
  BlogPost(
    id: 'boundaries-at-work',
    title: 'Setting boundaries with colleagues',
    summary:
        'Phrases and approaches for when someone at work crosses a line, big or small.',
    category: 'At work & campus',
    body: r'''
Not every uncomfortable moment at work is a big incident. Sometimes it is a "joke" that is not funny, a hand on your shoulder that stays too long, late-night messages about non-work topics, or comments on your clothes. These moments can still wear you down. You are allowed to set boundaries, and you do not have to wait until something gets worse.

## You decide what is okay

There is no universal rule for what feels comfortable. One person may be fine with a friendly hug from a colleague; another may not. What matters is what feels right to you. If something is unwelcome, it is reasonable to say so.

## Simple phrases that work

Short, clear and calm statements often work best. For example:

- "Please do not comment on my appearance."
- "I am not comfortable with that. Let us keep it professional."
- "Please do not message me about non-work things after hours."
- "That joke is not okay with me."
- "Let us discuss this in the meeting room, with the door open."

You do not have to smile or soften it. You also do not have to explain or justify your boundary.

## If speaking up feels risky

Sometimes the person is senior to you, or you are worried about the reaction. Other options include:

- replying only in writing, on official channels, so there is a record
- avoiding being alone with the person, and bringing a colleague to meetings
- talking to a trusted colleague, mentor or HR, just to share what is happening
- keeping a private note of what happened, with dates, times and anyone present

## When it is harassment

If the behaviour is sexual in nature and unwelcome, it may be sexual harassment under the POSH Act. Workplaces with 10 or more employees must have an Internal Committee to hear complaints. You can approach the committee whether or not you have already said something to the person. If your workplace is smaller, the law provides for a Local Committee at the district level.

## Supporting others

If you see a colleague being made uncomfortable, small actions help. You might interrupt with a work question, check in with them afterwards, or offer to be a witness if they decide to report. Workplaces change when people stand up for each other.

## Be kind to yourself

Many people second-guess themselves after these moments. "Was I overreacting?" "Did I encourage it?" Setting a boundary is not an overreaction, and you are never responsible for someone else's behaviour.
''',
  ),

  // ------------------------------------------------------------ Know your rights
  BlogPost(
    id: 'zero-fir',
    title: 'Zero FIR: you can report at any police station',
    summary:
        'What Zero FIR means, why it matters, and what to expect when you file one.',
    category: 'Know your rights',
    body: r'''
One of the most useful things to know about reporting a crime in India is the Zero FIR. It means you can go to any police station to report a cognisable offence, whatever area the crime took place in. The police there cannot turn you away because "it is not our jurisdiction". This is general information, not legal advice.

## What is an FIR?

An FIR, or First Information Report, is the written record the police make when they receive information about a cognisable offence. Cognisable offences are generally the more serious ones, where the police can begin investigating without a court's permission. Many crimes against women, including sexual assault and stalking, fall in this category.

## What makes it "zero"

Normally, an FIR is registered at the police station of the area where the crime happened, and given a number in that station's records. With a Zero FIR, the station you go to registers the complaint, and then transfers it to the station that has jurisdiction. That station then takes up the investigation.

This matters because:

- you may be far from where it happened, or not know which station covers that area
- you should not lose precious time going from station to station, especially when evidence or medical care is involved
- it reduces the chance of being sent away when you are already distressed

## When you go to the station

- You can give your information orally, and the police should write it down and read it back to you. Check it carefully before you sign.
- You are entitled to a free copy of the FIR. Ask for it.
- For certain offences against women, the law provides for the statement to be recorded by a woman police officer.
- You can take a friend or family member with you for support.

## If the police refuse

Refusing to register an FIR for a cognisable offence is not how the law is meant to work. If this happens, options include sending your complaint in writing to the Superintendent of Police or Deputy Commissioner of Police, approaching a magistrate, or contacting a women's commission. A lawyer or a women's helpline (1091, or 181 in many states) can help you work out the next step.

## Online, too

Many states have online portals where you can file some kinds of complaints. For cyber crime, you can report on cybercrime.gov.in or call 1930.

## In an emergency

If you are in danger right now, call 112. Filing an FIR can come later, when you are safe.

Knowing about Zero FIR will not make reporting easy, but it does take away one unnecessary barrier. Share it with the women in your life.
''',
  ),
  BlogPost(
    id: 'going-to-the-police',
    title: 'Going to the police: what to expect',
    summary:
        'A practical guide to visiting a police station, so the process feels a little less unknown.',
    category: 'Know your rights',
    body: r'''
Walking into a police station can feel intimidating, especially when you are already upset. Knowing roughly what to expect can make it a little easier. Experiences vary from place to place, and this is general information rather than legal advice.

## Before you go

- If you can, take someone you trust with you. You have every right to have support.
- Write down what happened while it is fresh: dates, times, places, what was said and done, and the names or descriptions of people involved. It does not need to be perfect.
- Gather any evidence you have, such as screenshots, messages, photos of injuries, medical documents or the names of witnesses.
- Carry an ID, though you should not be turned away simply for not having one.

## At the station

- Ask to speak to the duty officer, and explain that you want to report an offence.
- For certain offences against women, the law provides for statements to be recorded by a woman police officer. You can ask for this.
- You can speak in your own language. If you need help understanding, ask.
- Read your statement or FIR carefully before you sign. If something is wrong or missing, ask for it to be corrected.
- You are entitled to a free copy of the FIR. Keep it safely, with the FIR number and the name of the officer handling your case.

## Remember Zero FIR

You can report a cognisable offence at any police station, whatever the area where it happened. The station registers a Zero FIR and transfers it to the right station.

## If you need medical care

Your health comes first. If you are injured or have been sexually assaulted, you can go to a hospital before or after going to the police. Hospitals are required to give first aid and treatment to survivors of sexual assault free of charge. You can call 108 or 102 for an ambulance.

## If you feel unheard

Not every experience at a police station is a good one. If your complaint is not taken seriously, you can:

- put your complaint in writing and send it to senior officers, such as the Superintendent of Police or Deputy Commissioner of Police
- contact the National Commission for Women or your state women's commission
- reach out to a women's helpline, 1091, or 181 in many states, or to a legal aid service

## After you report

The investigation can take time. Keep a file of every document and note the dates of your conversations with the police. Lean on the people around you. Reporting is a brave step, and whatever pace you take, it is your decision.
''',
  ),
  BlogPost(
    id: 'ncw-complaint',
    title: 'How to reach the National Commission for Women',
    summary:
        'What the NCW does, when you might contact it, and how to file a complaint online.',
    category: 'Know your rights',
    body: r'''
The National Commission for Women (NCW) is a statutory body set up to protect and promote the rights of women in India. Most states also have their own State Commission for Women. Knowing that these commissions exist, and that you can contact them directly, gives you one more option when other routes feel blocked.

## What the commission can do

The NCW receives complaints from women about violations of their rights. Depending on the complaint, it can take steps such as:

- asking the police or other authorities to look into a matter and report back
- calling the parties involved for counselling or a hearing
- following up when complaints are not being acted on

It is not a court and does not replace the police. It can, however, add weight to a complaint and help push for action.

## When you might contact it

People reach out to the NCW for many reasons, including:

- domestic violence or dowry harassment
- sexual harassment at work or elsewhere
- the police not registering or acting on a complaint
- harassment online
- denial of rights in the workplace or within the family

You do not have to have tried everything else first.

## Filing a complaint online

The NCW accepts complaints online through the complaint registration section of its official website. Search for the National Commission for Women and use the official government site, which ends in .gov.in or .nic.in. In general, you will be asked for:

- your name and contact details
- details of the person or people the complaint is against
- a description of what happened, with dates and places
- any supporting documents, such as an FIR copy, screenshots or letters

You can also send a complaint by post. Keep a note of your complaint or registration number so you can follow up.

## Writing your complaint

Keep it clear and in order. Start with who you are, then explain what happened in date order, what you have already done (for example, a police complaint) and what help you are asking for. Attach copies, not originals, of your documents.

## In wosafe

The swipe button on the home screen lets you call the NCW directly. It is a swipe rather than a tap so it is not triggered by accident.

## Other help

If you need help right now, 112 is the national emergency number. Women's helplines, 1091, or 181 in many states, can also guide you to services near you. Contacting a commission can feel like a big step, but it exists for exactly this purpose: to stand with women whose rights are not being respected.
''',
  ),
  BlogPost(
    id: 'domestic-violence-options',
    title: 'Domestic violence: knowing your options',
    summary:
        'The protections the law offers, where to find help, and how to plan for safety at your own pace.',
    category: 'Know your rights',
    body: r'''
Domestic violence is not only physical. It can be emotional, verbal, sexual or financial: being insulted and threatened, having your money controlled, being cut off from friends and family, or being harassed over dowry. If any of this is happening to you, it is not your fault, and you are not alone. This is general information, not legal advice. Every situation is different, and you know yours best.

## What the law offers

The Protection of Women from Domestic Violence Act, 2005, covers women in a domestic relationship, including wives, women in relationships in the nature of marriage, mothers, sisters and daughters. Under this law, a magistrate can grant different kinds of relief, including:

- protection orders, which stop the abuser from committing violence or contacting you
- residence orders, which protect your right to live in the shared household
- monetary relief for expenses and losses
- custody orders for children

Protection Officers are appointed under the Act to help women file applications and reach services. You do not have to file a police case to use this law, although you can do both.

## Where to find help

- Women's helplines, 1091, or 181 in many states, can talk through your options and connect you with local support.
- One Stop Centres, also called Sakhi centres, operate in many districts. They offer support such as medical help, police assistance, legal aid, counselling and temporary shelter in one place.
- The National Commission for Women and State Commissions for Women accept complaints.
- If you are in immediate danger, call 112.

## Planning for safety, at your pace

Leaving is not the only choice, and it is not always the safest one right away. Many women stay for a time while they prepare. Some things that can help:

- Keep copies of important documents, such as ID, bank papers, certificates and children's documents, with a trusted person or in a secure place online.
- Save some money where it cannot be easily found or controlled, if that is possible.
- Agree on a code word with a trusted friend or neighbour that means "please call for help".
- Know the safest rooms in your home, away from the kitchen and with a way out.

## On your phone

If someone checks your phone, think about which apps, messages and call logs they might see. wosafe's SOS texts your saved contacts your location while the app is open. Consider whether keeping it visible is safe for you, and choose what fits your situation.

## You deserve to be safe

Reaching out, even just to talk, is a strong first step. Whatever you decide, and whenever you decide it, help will still be there.
''',
  ),

  // --------------------------------------------------------- Self-care & support
  BlogPost(
    id: 'after-a-frightening-experience',
    title: 'After a frightening experience',
    summary:
        'Gentle ways to look after your body and mind after something scary has happened.',
    category: 'Self-care & support',
    body: r'''
Being followed, harassed, threatened or hurt can stay with you long after the moment itself. Whether it happened an hour ago or years ago, your reactions are valid. There is no right way to feel, and no deadline for feeling better.

## Common reactions

People react in many ways. You might notice:

- feeling shaky, numb, or as if it did not really happen
- replaying the event, or having trouble sleeping
- feeling jumpy, on edge, or anxious in places that remind you of it
- anger, sadness, guilt or shame
- not wanting to talk about it at all

These are normal responses to an abnormal experience. They do not mean you are weak or that something is wrong with you.

## In the first few hours

- Get somewhere you feel safe, and if you can, be with someone you trust.
- If you are hurt, seek medical care. You can call 108 or 102 for an ambulance.
- If you want to report what happened, writing down details while they are fresh can help later. But your safety and wellbeing come first.
- Drink some water, wrap yourself in something warm, and breathe slowly. Small physical comforts help your body settle.

## In the days after

- Try to keep some routine: eating, sleeping and moving gently, even if it is less than usual.
- Let the people close to you know what you need, whether that is company, distraction, help with tasks or space.
- Notice what helps you feel grounded. For some it is prayer, music or a walk; for others it is cooking, drawing or talking.
- Be careful with anything that numbs feelings for a while but makes things harder later.

## Talking to someone

You do not have to tell your story to anyone before you are ready. When you are, a trusted friend, a family member or a counsellor can help. Women's helplines, 1091, or 181 in many states, can also listen and connect you with services such as counselling or legal help.

## When to seek more support

If weeks have passed and you still cannot sleep, feel panic often, avoid daily activities, or feel hopeless, it may help to see a doctor or mental health professional. This is not a failure. It is the same as seeing a doctor for an injury that is slow to heal.

## A reminder

Whatever happened, it was not your fault. Not because of what you wore, where you were, the time of day, or what you did or did not do. Healing is not a straight line, and you are allowed to take all the time you need.
''',
  ),
  BlogPost(
    id: 'supporting-a-friend',
    title: 'How to support a friend who confides in you',
    summary:
        'What to say, what to avoid, and how to help without taking over.',
    category: 'Self-care & support',
    body: r'''
When a friend, sister, colleague or daughter tells you that something frightening or hurtful has happened to her, the way you respond can make a real difference. You do not need to have all the answers. Listening well is often the most helpful thing you can do.

## First, listen

- Find a private, quiet moment, and give her your full attention.
- Let her share as much or as little as she wants. Avoid pushing for details.
- Silence is fine. You do not have to fill every pause.

## Words that help

Simple, warm statements go a long way:

- "Thank you for telling me."
- "I believe you."
- "It is not your fault."
- "You did what you could to get through it."
- "I am here. What would help right now?"

## Words to avoid

Even with the best intentions, some questions can feel like blame:

- "Why were you there so late?"
- "What were you wearing?"
- "Why did you not fight back or shout?"
- "Why did you not tell anyone sooner?"

People respond to danger in many ways, including freezing. Questions like these suggest she could have prevented it, which is never true.

## Let her lead

It can be tempting to take charge: to call her family, confront the person, or rush her to the police. Unless she is in immediate danger, try to let her decide. You might say, "Would you like help thinking about your options?" Then share what you know:

- She can report at any police station, thanks to Zero FIR.
- Women's helplines, 1091, or 181 in many states, can offer guidance.
- For online harassment, there is cybercrime.gov.in and the helpline 1930.
- For workplace harassment, there may be an Internal Committee under the POSH Act.

If she does not want to do anything right now, that is her choice. Your support should not depend on what she decides.

## Practical help

Offer specific things rather than "let me know if you need anything". For example: going with her to a doctor or a police station, sitting with her while she makes a call, helping collect screenshots, or simply bringing food.

## Keep it private

Do not share her story with others without her permission, even with good intentions.

## Look after yourself, too

Hearing about someone else's pain can be heavy. It is okay to talk to someone you trust about how you are feeling, without sharing her private details. You cannot pour from an empty cup.

## Keep checking in

A message days or weeks later, saying "Thinking of you, how are you doing?", reminds her that she is not alone.
''',
  ),
  BlogPost(
    id: 'build-your-safety-circle',
    title: 'Build your safety circle',
    summary:
        'Choosing your trusted contacts, agreeing a code word, and making a simple plan together.',
    category: 'Self-care & support',
    body: r'''
Safety is rarely something we manage alone. A small circle of people who know your plans, check on you and know what to do if you need help is one of the most reassuring things you can build. It costs nothing, and it often brings people closer.

## Who belongs in your circle

Think about people who:

- usually answer their phone, or reply quickly
- stay calm under pressure
- live nearby, or can arrange help where you are
- respect your choices and privacy

This might be a parent, sibling, partner, flatmate, close friend or colleague. A mix works well: someone at home, someone near where you work or study, and someone who is often awake late.

## Have the conversation

Tell each person you have added them, and agree on what to do. For example:

- "If you get an SOS from me, please call me first."
- "If I do not answer, call the next person on my list."
- "If neither of us can reach me, go to the location in the message if you can, or call 112 and share the link."

Talking it through once, on an ordinary day, makes a real difference when it matters.

## Agree on a code word

A code word or phrase lets you ask for help without anyone around you knowing. It could be a question about a pet you do not have, or a dish you never cook. If you send it or say it on a call, your circle knows to call you with an excuse to leave, come and get you, or call for help, whatever you agreed in advance.

## Share plans, not your whole life

You do not have to report every move. Many people share only:

- when they are travelling somewhere new or late at night
- when meeting someone for the first time
- when they expect to arrive somewhere, and a quick "reached" when they do

## Make it two-way

Offer the same support to the people in your circle. When everyone looks out for each other, it feels like care rather than checking up.

## Using wosafe

Add your circle to the Contacts tab. When you press SOS, wosafe texts all of them your location while the app is open. Get Home Safe lets you pick one person to receive your location every 15 minutes while you travel. Send a test alert once, so everyone knows what the message looks like.

## Keep it fresh

People move, change numbers or go through busy seasons. Review your circle every few months, and update your contacts in wosafe when anything changes.
''',
  ),
  BlogPost(
    id: 'trust-your-gut',
    title: 'Trust your gut without living in fear',
    summary:
        'Listening to your instincts while still saying yes to the life you want.',
    category: 'Self-care & support',
    body: r'''
Many of us have felt it: a tightness in the stomach, a sense that something is not right, a voice that says "leave". Often we talk ourselves out of it because we do not want to seem rude or dramatic. At the same time, nobody wants to live constantly on guard. There is a balance, and it is yours to find.

## Your instincts are information

That uneasy feeling is your mind noticing small details faster than you can put them into words: a tone of voice, someone standing too close, a story that does not add up. You do not need proof before acting on it. "I just did not feel right" is a perfectly good reason to:

- cancel a ride
- leave a party or a meeting early
- cross the road
- decline a drink, a lift or an invitation
- end a conversation

If you turn out to be wrong, the cost is usually small: a slightly awkward moment or a few extra minutes. That is a fair trade.

## Being polite is optional

We are often taught to be agreeable and avoid making a fuss. But you do not owe anyone your time, your phone number, a smile or an explanation. A clear "No, thank you", without apology, is enough.

## Fear and caution are different

Caution is about having a few habits and a plan, then getting on with your day. Fear is when worry starts to take over and shrink your world. If you notice you are avoiding places and people you used to enjoy, or feeling anxious most of the time, it may help to talk to someone you trust or a counsellor.

## Preparation brings freedom

Small preparations can actually make you feel freer:

- knowing that 112 works anywhere in India
- having a safety circle who knows your plans
- keeping your phone charged and wosafe set up, with your contacts saved
- knowing you can leave any situation, at any time

When those basics are in place, you can say yes to the trip, the late class, the new job or the night out with more confidence.

## Be kind to your past self

If you ever ignored your gut and something went wrong, please do not blame yourself. Hindsight makes things look clearer than they were. The responsibility for harm always lies with the person who caused it.

## Your world is yours

Safety advice should never be a list of reasons to stay home. The goal is not a smaller life, but a bigger one, lived on your own terms, with the right support around you.
''',
  ),
];
