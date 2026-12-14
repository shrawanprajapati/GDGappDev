# Student access

Call `my_student_access()` as the signed-in user. Each result is one published campus. No rows means no student access. A failed request must also keep the dashboard closed.

- `campus_email` means Supabase confirmed the account address, a matching email or verified Google identity exists, and an enabled rule matched. It does not certify current enrollment.
- `manual` means an authorized reviewer marked the student membership verified. Academic fields are empty without a matching email rule.
- A rejected student membership overrides a matching address. Pending requests are review records. A matching confirmed email can qualify independently. Never authorize directly from pending requests.
- The database checks each request against current Auth records. It does not write permanent approval rows for email matches. Removing a rule revokes its automatic grants on the next check. Previously downloaded files can remain on a device.

The profile and file policies protect user-owned data. For future campus-specific tables, also match the row's college ID in the policy, for example `college_id in (select a.college_id from uniloop_private.student_access() a)`. Club editing has its own explicit assignments.

## Adding a college

Confirm the institution's domain, student address formats, and program codes with its administration. Add the college unpublished. In a reviewed migration, add one rule per domain and program prefix. For a fictional address `cs00202410@example.edu` with the year in digits 3 through 6, use this example after creating the college.

```sql
insert into uniloop_private.student_email_rules
  (college_id, domain, prefix, branch, roll_digits, year_position, year_digits)
values ((select id from public.colleges where slug='example'), 'example.edu',
        'cs', 'Computer Science', 8, 3, 4);
```

The prefix may be empty. Two-digit entry years use 20YY. Other formats need a new parser and tests before activation. A domain and prefix pair can belong to only one campus. Clients have no direct access to the rules table by design.

Run `node supabase/tests/foundation.mjs` from the Flutter project after installing the test dependency listed in the test file. Test valid and invalid identities, rejection, disabled rules and isolation between campuses. Connect that campus's dashboard and clubs before publishing. Flutter currently routes only the IIT Indore slug (`iiti`).
