
CloudByte Linux Project
Section 02: File Management and Permissions
Permissions Test Report

Environment:
Amazon Linux 2023 running in Lima VM (cloudbyte).

Tests performed:

1. Engineering directory
   - Owner: root
   - Group: engineering
   - Permission: 2770
   - Result: PASS

2. Marketing directory
   - Owner: root
   - Group: marketing
   - Permission: 2770
   - Result: PASS

3. Operations directory
   - Owner: root
   - Group: operations
   - Permission: 2770
   - Result: PASS

4. Shared Dropbox
   - Owner: root
   - Group: admins
   - Permission: 1773
   - Result: PASS

5. Sample files
   - Checked required files in all three team directories.
   - Result: PASS

6. Setgid inheritance
   - Engineering test file inherited engineering group.
   - Marketing test file inherited marketing group.
   - Operations test file inherited operations group.
   - Result: PASS

Verification command:
sudo bash /host/verify-permissions.sh

Final result:
16 tests passed.
0 tests failed.

Conclusion:
All 16 automated permission verification checks passed.
Team directory permissions, ownership, Dropbox configuration,
sample files, and setgid group inheritance were verified.

--------------------------------------------------
Section 02: AWS EC2 Deployment Verification
Date: 02 December 2026

Environment:
Amazon Linux 2023 running on AWS EC2.

Tests performed:

1. Engineering directory
   - Owner: root
   - Group: engineering
   - Permission: 2770
   - Result: PASS

2. Marketing directory
   - Owner: root
   - Group: marketing
   - Permission: 2770
   - Result: PASS

3. Operations directory
   - Owner: root
   - Group: operations
   - Permission: 2770
   - Result: PASS

4. Admin directories
   - /shared/company-docs
   - /logs/reports
   - Owner: root
   - Group: admins
   - Permission: 775
   - Result: PASS

5. Department group inheritance
   - Alice's file inherited engineering group.
   - Emma's file inherited marketing group.
   - Henry's file inherited operations group.
   - Result: PASS

6. Department access restrictions
   - Alice could not access marketing.
   - Emma could not access operations.
   - Henry could not access engineering.
   - Result: PASS

7. Admin access
   - Kate successfully created files in both admin directories.
   - Leo successfully created files in both admin directories.
   - Result: PASS

8. Unauthorized write restrictions
   - Alice could not create files in company-docs.
   - Emma could not create files in reports.
   - Result: PASS

Conclusion:

All manual EC2 permission verification tests passed.
Department access restrictions, directory ownership,
permissions, setgid inheritance, and admin access
were successfully verified.

Note:
The 16 automated checks above apply to the Lima VM.
EC2 verification results are recorded separately.
