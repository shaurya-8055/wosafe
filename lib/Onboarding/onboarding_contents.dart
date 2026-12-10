class OnboardingContents {
  final String title;
  final String image;
  final String desc;

  OnboardingContents({
    required this.title,
    required this.image,
    required this.desc,
  });
}

List<OnboardingContents> contents = [
  OnboardingContents(
    title: "Scared to walk alone?",
    image: "assets/wosafe_logo.png",
    desc:
        "Let's help you!\nUse wosafe's great features to ensure your personal safety",
  ),
  OnboardingContents(
    title: "Send Alerts with Live Location!",
    image: "assets/icons/alert1.png",
    desc: "Share instant alerts with your loved ones in just one tap",
  ),
  OnboardingContents(
    title: "Shake detector",
    image: "assets/shake.png",
    desc: "wosafe detects shake frequency to send alerts",
  ),
  OnboardingContents(
    title: "Help at your fingertips",
    image: "assets/women.png",
    desc: "wosafe instantly connects you with the concerned authorities",
  ),
  OnboardingContents(
    title: "Periodic Location Updates",
    image: "assets/liveloc.png",
    desc:
        "Share location periodically with your loved ones to help them track you",
  ),
  OnboardingContents(
    title: "Spy Camera Detector",
    image: "assets/spy.png",
    desc:
        "wosafe uses magnetometers and gyroscopes sensors to detect spy camera",
  ),
  OnboardingContents(
    title: "Personal Safety at your Fingertips",
    image: "assets/wosafe_logo.png",
    desc: "Always Stay Connected for a safer walk\nFight Back! Be Alert!",
  ),
];
