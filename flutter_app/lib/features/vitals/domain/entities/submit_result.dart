enum SubmitResultStatus {
  submitted,
  queued,
}

class SubmitResult {
  final SubmitResultStatus status;

  const SubmitResult(this.status);

  bool get isSubmitted => status == SubmitResultStatus.submitted;
  bool get isQueued => status == SubmitResultStatus.queued;

  static const SubmitResult submitted = SubmitResult(SubmitResultStatus.submitted);
  static const SubmitResult queued = SubmitResult(SubmitResultStatus.queued);
}
