class OnboardingModel {
  final String image;
  final String title;
  final String description;

  const OnboardingModel({
    required this.image,
    required this.title,
    required this.description,
  });
}

const List<OnboardingModel> onboardingItems = [
  OnboardingModel(
    image: 'assets/images/auth_img/onbording1.png',
    title: 'Tell your needs',
    description:
        'From housework to business staffing — choose from 31 categories and find help easily.',
  ),
  OnboardingModel(
    image: 'assets/images/auth_img/onbording2.png',
    title: 'Chose verified Workers ',
    description:
        'Chose CNIC verified, — Verified, Rated Workers — Hire Directly or Post Jobs and Get Bids. Safe and Quality Work.',
  ),
  OnboardingModel(
    image: 'assets/images/auth_img/onbording3.svg',
    title: 'Fair compensation for hard work',
    description:
        'Enjoy secure escrow payments from the comfort of your home. Payment is transferred only after the job is completed.',
  ),
];
