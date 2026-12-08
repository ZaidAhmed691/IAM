# Entra ID Baseline as Code

Bringing a Microsoft Entra ID tenant that was built by hand under proper control:
written down in code, reviewed before changes, and recorded in version history.

Built as a hands-on learning project. The tenant is a lab, but the problems it
solves are the ones real organisations have.

---

## The problem this solves

Most Entra tenants start the same way. Someone clicks through the portal to
create users, groups and settings. It works, and then three things go wrong
over time.

**Nothing says what "correct" looks like.** A year later, nobody can tell you
whether a setting is deliberate or was changed by someone in a hurry.

**Changes happen with no review.** A click in the portal takes effect
immediately. There is no step where a second person checks it first.

**There is no explanation of why.** Audit logs record that something changed.
They do not record the reason, or what the full configuration looked like
before and after.

Managing the configuration as code fixes all three. The code is the written
record. The preview step is the review. The commit history is the explanation.

---

## What is in this repo

```
IAM/
├── .gitignore                      Keeps sensitive files out of version control
├── README.md                       This file
└── entra-baseline/
    ├── providers.tf                Connects Terraform to the tenant
    ├── users.tf                    Looks up existing users by name
    ├── groups.tf                   The three department groups
    ├── roles.tf                    Admin role assignments
    └── Test-EntraBaseline.ps1      Checks settings Terraform cannot manage
```

---

## How it fits together

```
   Your laptop
   ┌─────────────────────────────┐
   │  Terraform   Azure CLI      │
   │      │           │          │
   │      └─────┬─────┘          │
   └────────────┼────────────────┘
                │
                ▼
      Microsoft Graph  ← the doorway to everything in the tenant
                │
                ▼
      Microsoft Entra ID tenant
        users, groups, roles, settings

   Git / GitHub  ← every change, with a reason, in order
```

Terraform and the Azure CLI both talk to Microsoft Graph. Graph is the single
doorway into the tenant. The portal uses it too. Working through code is simply
using the same door by a different route.

---

## Two kinds of configuration, two tools

Not everything in a tenant can be managed the same way, and it is worth being
clear about why.

**Things you create** — users, groups, role assignments. Terraform handles
these well, so they live in the `.tf` files.

**Settings that control how the whole tenant behaves** — who can invite
outsiders, whether ordinary users can approve apps, which sign-in methods are
switched on. Terraform cannot manage most of these, so they are covered by the
PowerShell check script instead.

Using one tool and pretending it covers everything would leave a gap nobody
could see.

---

## What Terraform manages

Three department security groups, each with the department manager as owner:

| Group | Owner | Purpose |
|---|---|---|
| SG-Finance | Finance Manager | Finance department access |
| SG-HR | HR Manager | HR department access |
| SG-IT | IT lead | IT department access |

Plus one admin role assignment: a day-to-day admin account holding
**User Administrator** and nothing more.

### What Terraform deliberately does not manage

**Group membership.** People join teams, move between them and leave,
constantly. That job belongs to a joiner/mover/leaver process driven by HR or
a ticketing system. If Terraform also managed membership, the two would undo
each other's changes in a loop. The code tells Terraform to leave membership
alone.

**Global Administrator.** For Terraform to hand out the most powerful role in
the tenant, Terraform's own identity would need that power. Anyone who
compromised the automation would then own everything. Emergency break-glass
accounts are also meant to be managed deliberately, by hand. These stay out of
code and are monitored instead.

Deciding what automation is *not* allowed to do is as much a part of the design
as what it does.

---

## What the check script covers

`Test-EntraBaseline.ps1` reads tenant settings and reports pass or fail against
the intended baseline. It changes nothing.

**Checked automatically:**

| Setting | Expected | Why |
|---|---|---|
| Who can invite guests | Admins and designated inviters only | Stops anyone bringing outsiders into the tenant unnoticed |
| What guests can see | Most restricted level | A guest should not be able to browse the whole directory |
| Users can create tenants | No | Prevents unmanaged directories holding company data |
| Users can register apps | No | Closes a common route for consent-based attacks |

**Checked by hand**, because the sign-in method available in this lab cannot
read them:

- Admin consent workflow is on
- Security defaults are enabled
- SMS sign-in is disabled
- Voice call sign-in is disabled

Being explicit about which checks are automatic and which are manual matters.
A script that quietly skips things is worse than one that tells you what it
cannot see.

---

## Findings

Bringing existing configuration under code control meant looking at it
properly. That turned up seven things.

| # | Finding | Why it matters | Action |
|---|---|---|---|
| 1 | Finance group named `SG - Finance`, with stray spaces | Inconsistent naming makes groups hard to find, and duplicates easy to create by accident | Renamed to `SG-Finance` in code |
| 2 | HR group had no owner | Owners are the people who confirm who should still have access. With no owner, nobody reviews it | Department manager made owner |
| 3 | Break-glass emergency account owned a group | Emergency accounts should be unused. Every routine use is another chance for them to be exposed, and it makes alerting on their use noisy | Removed; manager made owner instead |
| 4 | Admin role applies to the entire tenant | Wider than the job needs | Recorded. Scoping to a department needs a paid licence (see production notes) |
| 5 | Any user could register applications | App registrations are how consent attacks work. An attacker with one compromised account could register an app as a quiet way back in | Turned off |
| 6 | Any user could create new tenants | People do this by accident while trying out trials. It creates directories holding company data that nobody manages | Turned off |
| 7 | Passkeys enabled for all users, not the intended pilot group | Not harmful, but a gap between intent and reality. Found only because the intent was written down | Recorded |

Findings 1 to 3 were found by reading the configuration during import.
Findings 5 to 7 were found by writing the baseline down and checking it.

That is the point of the exercise. None of these were visible while the tenant
was managed by clicking.

---

## Design decisions and the reasoning

**Existing groups were adopted, not recreated.** Real organisations never start
from an empty tenant. They start with years of manual setup. Terraform was told
to take ownership of the groups that already existed, without deleting or
rebuilding them. Every change was previewed first and confirmed to show
`0 to destroy` before being applied.

**Department groups are protected against deletion.** In Terraform, removing a
block of code deletes the real thing. Deleted Entra security groups cannot be
recovered, and every app permission granted through them goes with them. The
three groups are marked so Terraform refuses any plan that would delete them.

This protection has a limit worth knowing: it only works while the code is
there. Delete the block and the protection goes with it. That gap is covered by
requiring a second person to review changes, not by the tool.

**Users are looked up by name, not by ID.** Code that reads
`data.azuread_user.divya` can be reviewed by a human. Code full of long
identifiers cannot.

**Sensitive files never reach version control.** Terraform keeps a record of
everything it manages, and saved previews can contain sensitive values. Both
are excluded from Git, and the exclusion list was checked before the first
commit rather than afterwards.

---

## Mapping to standards

**ISO/IEC 27001:2022, Annex A**

| Control | How this project addresses it |
|---|---|
| A.5.15 Access control | Access granted through defined groups, documented in code |
| A.5.16 Identity management | Identity lifecycle separated from configuration; naming made consistent |
| A.5.18 Access rights | Group owners identified so access can actually be reviewed |
| A.8.2 Privileged access rights | Admin roles inventoried; least privilege for day-to-day work; emergency account kept unused |
| A.8.5 Secure authentication | Multi-factor sign-in enforced; weak methods disabled; passkeys available |

**CIS Controls v8**

- Control 5, Account Management: admin accounts inventoried, separate accounts for separate purposes
- Control 6, Access Control Management: access granted through groups, settings verified against a written baseline

---

## What I would do differently in production

This is a lab. Several things here are fine for learning and wrong for a real
organisation.

**Automation should not run as a Global Administrator.** Terraform currently
signs in as a full admin. In production it should have its own identity with
only the specific permissions it needs, and nothing more.

**Terraform's records should not live on a laptop.** They should be stored
centrally, encrypted, with locking so two people cannot apply conflicting
changes at once.

**Changes should go through a pipeline with a required reviewer.** Here, the
same person writes, reviews and applies. In production the preview should be
checked and approved by someone else before anything is applied.

**Admin roles should expire.** Here they are permanently switched on. With a
paid licence, admins can request their role only when they need it, with
approval, and it switches off automatically afterwards. Nothing becomes
stale because nothing stays on.

**Roles should be scoped.** The admin account here can manage every user in the
tenant. With a paid licence, an HR helpdesk admin can be limited to HR staff
only, so a mistake or a compromise affects far less.

**Guest accounts should be reviewed on a schedule.** Vendors finish projects.
Their accounts usually do not get removed unless something forces the question.

**The baseline check should run automatically.** Right now it runs when someone
remembers. It should run weekly and report on its own.

---

## Known limitations

The Microsoft Graph PowerShell tool could not be set up in this tenant, so four
settings are verified by hand rather than by the script. They are listed in the
check script's output, with where to find each one.

The tenant uses the free tier of Entra ID. Conditional Access, time-limited
admin roles, access reviews and scoped administration all require a paid
licence and are covered in later projects.

---

## What I learned

The technical skills are the smaller half of this.

The larger half is the habits. Look at what exists before changing it. Read the
preview line by line, including the lines you did not expect. Change one thing
at a time. Write down why. Decide in advance what automation must never be
allowed to do. Test that a safeguard actually works rather than assuming it
does.

The most useful finding in the whole project came from a control working
correctly: restricting who can approve applications blocked a tool I wanted to
use, and the fix was to approve it deliberately as an admin. A security control
that never gets in anyone's way is usually not doing anything.

---