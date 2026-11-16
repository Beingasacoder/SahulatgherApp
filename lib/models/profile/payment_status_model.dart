enum PaymentStepState {
  done,
  current,
  pending,
}

class PaymentTimelineModel {
  final String title;
  final String subtitle;
  final String trailing;
  final PaymentStepState state;

  const PaymentTimelineModel({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.state,
  });
}

class PaymentStatusModel {
  final String amount;
  final String description;
  final String securityStatus;
  final List<PaymentTimelineModel> steps;

  const PaymentStatusModel({
    required this.amount,
    required this.description,
    required this.securityStatus,
    required this.steps,
  });
}

const paymentStatusData = PaymentStatusModel(
  amount: 'Rs 4,500',
  description: 'Held for home wiring repair project',
  securityStatus: 'Secured',
  steps: [
    PaymentTimelineModel(
      title: 'Payment Held',
      subtitle: 'Rs 4,500 held secure',
      trailing: '12 Nov',
      state: PaymentStepState.done,
    ),
    PaymentTimelineModel(
      title: 'Work in Progress',
      subtitle: 'Worker has started the work',
      trailing: '13 Nov',
      state: PaymentStepState.current,
    ),
    PaymentTimelineModel(
      title: 'Work Completed',
      subtitle: 'Worker will mark it complete',
      trailing: 'Pending',
      state: PaymentStepState.pending,
    ),
    PaymentTimelineModel(
      title: 'Payment Release',
      subtitle: 'After your approval',
      trailing: 'Pending',
      state: PaymentStepState.pending,
    ),
  ],
);