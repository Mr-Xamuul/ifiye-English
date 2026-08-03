# Ifiye English V1 Pilot Scope

## Definition of Done

The pilot build is ready when all of the following are true:

- Only A1 and A2 content is packaged and visible in the application.
- A1 lessons unlock in order, and each next unit requires a passing score on the previous unit quiz.
- A1 Final Review requires passing Unit 10, and the A1 Final Exam requires completing the Final Review.
- A2 remains locked until the learner passes the A1 Final Exam.
- A2 lessons unlock in order, and each next unit requires a passing score on the previous unit quiz.
- A2 Final Review requires passing Unit 12, and the A2 Final Exam requires completing the Final Review.
- A missing or malformed level file does not hide other valid levels.
- A temporary catalog-loading failure presents a retry action that can recover without restarting the app.
- Automated tests cover content isolation, loading recovery, and the A1-to-A2 progression gates.
- `flutter analyze` and the full Flutter test suite complete without failures.

## Out of Scope

The V1 pilot does not include:

- B1, B2, C1, or C2 content and navigation.
- Cloud accounts, synchronization, or remote progress storage.
- Payments, subscriptions, or entitlement management.
- AI-generated lessons, tutoring, or assessment.
- Community, social, leaderboard, or messaging features.

These items require a separate post-pilot scope and release decision.
