# Project Brief: Dorm Finder

## 1. Problem
A student looking for a dorm near school or an internship finds options in many chats and posts. Prices are hard to compare because water, electricity, Wi-Fi, deposit and fare are listed separately from rent.

As a result, a dorm with low rent can cost more each month once bills and fare are added.

Assumptions to check with users (see questions 4 and 5):
- Details, photos and visit notes get lost across chats.
- Students forget to ask about safety and house rules during a visit.

**Goal:** Put all options in one place and show the real monthly cost of each.

## 2. User
**Main user:** One college student looking for a dorm in the Philippines, near a school or internship.

*Source: the app idea says "One college student looking for a dorm in the Philippines". The location is given, not assumed. Peso prices follow from it.*

Assumptions about this user:
- They have a limited monthly budget.
- They compare about 3 to 10 dorms.
- They use an Android phone during visits, often with weak or no data.
- They may use a laptop to compare options at home.

**Not users in version 1:** landlords, dorm managers, and groups sharing one list.

## 3. What they do today
All of these are assumptions to check with users:
- Save posts and take screenshots.
- Message landlords in chat apps.
- Ask friends and classmates.
- Write prices in a notes app or spreadsheet.
- Estimate the total cost in their head.

## 4. Similar apps
This table is from general knowledge. No search was done, so check it before relying on it.

| Option | Good at | Gap for this user |
|---|---|---|
| Facebook groups and Marketplace | Many listings | Costs are not in one format |
| Rental sites such as Lamudi or Rentpad | Search and filters | May not include fare, bills or visit notes |
| Google Sheets or Excel | Flexible totals | Needs setup; awkward for photos and checklists on a phone |
| Notes app | Fast and simple | No automatic totals or comparison |

**Our difference:** Dorm Finder does not find listings. It helps the student compare dorms they have already found. The name may suggest a search app, so the first screen should make this clear.

## 5. Version 1 scope
1. Add a dorm with rent, bills, deposit, fare and travel time.
2. Add photos and notes from a visit.
3. Fill in a safety and house rules checklist.
4. Compare dorms by real monthly cost and travel time.
5. Mark a dorm as contacted, visited or rejected.

**Platforms:** Android, web and desktop. *Source: the "Platform" line of the app idea.*

**Out of scope, from the app idea:** public listings, payments and accounts. iOS is also out because it is not on the platform list.

**Out of scope, assumed:** sync between devices and landlord chat.

### How real monthly cost works (assumption)
**Real monthly cost = rent + water + electricity + Wi-Fi + monthly fare**

- The deposit is a one-time cost, so it is shown separately and not added to the monthly cost.
- Bills already included in rent count as ₱0.
- Unknown costs are marked "unknown", never treated as ₱0. The total is then marked "incomplete".

**Example with made-up numbers:**

| | Dorm A | Dorm B |
|---|---|---|
| Rent | ₱3,500 | ₱4,500 |
| Water, electricity, Wi-Fi | ₱1,200 | ₱0 (included) |
| Monthly fare | ₱1,300 | ₱300 |
| **Real monthly cost** | **₱6,000** | **₱4,800** |
| Deposit (one-time) | ₱3,500 | ₱4,500 |

Dorm A has lower rent, but Dorm B costs ₱1,200 less each month.

## 6. What success looks like
**Main target:** In a test with 5 students, at least 4 can enter 3 dorms and correctly name the one with the lowest real monthly cost within 10 minutes, without help.

**Supporting targets:**
- Monthly totals are correct in 100% of the agreed test cases.
- All 5 features work with no internet on every platform confirmed for version 1 (see section 10). The web version may need one online visit first.
- Saved dorms, photos and notes remain after the app is closed and reopened, in all test cases.

The numbers 5, 4 and 10 are starting assumptions. Adjust them after the first user talks.

## 7. Limits
- **Time:** 3 weeks in total. This is assumed to include testing and fixes.
- **People:** One developer.
- **Skills:** Assumed to know basic Flutter. Offline storage and photo handling may be new.
- **Budget:** Free tools only.
- **Technology:** Flutter. Works offline, with no account.
- **Platforms:** Android, web and desktop, as listed in the app idea.
- **Desktop:** Assumed to mean Windows only in version 1.

## 8. Main risks

| Risk | Suggested response |
|---|---|
| Three platforms are a lot for one developer in 3 weeks | Confirm all three before design. Build Android first, but check web and desktop early. If time is short, ask the project owner to move web or desktop to a later version |
| Photos and offline storage work differently on web | Try a small photo-saving test on all confirmed platforms in week 1 |
| No sync means phone data will not appear on a laptop | Tell the user clearly in the app |
| Data is lost if the phone is lost or browser data is cleared | Show a warning; consider export after version 1 |
| Bills are often estimates (assumption) | Let the user mark a cost as an estimate, if time allows |

## 9. Questions for real users
Ask at least 5 students who recently looked for a dorm.

**Current habits**
1. Tell me about the last time you looked for a dorm. What did you do first?
2. How many dorms did you seriously compare, and where did you keep the details?
3. What cost surprised you after you moved in?
4. Have you ever been unable to find a dorm's details, photos or notes again? What happened?
5. After a visit, was there anything about safety or house rules you wished you had asked? What was it?

**Cost**

6. How are water and electricity charged: fixed, by meter, or shared?
7. How do you work out monthly fare? How many days do you travel, and do you go home on weekends?
8. Do you want the deposit shown separately or spread over your stay? Did you also pay advance rent?

**Decision**

9. What made you reject a dorm?
10. When would you pay more for a shorter trip?
11. Which safety and house rules matter most, such as curfew, visitors, cooking or fire exits?

**Use of the app**

12. During a visit, what would you have time to type or photograph?
13. Which devices would you use, and would no sync between them stop you from using the app?
14. Would you use this instead of your notes app or spreadsheet? Why or why not?

## 10. Next step
1. Ask users questions 6, 7, 8 and 13 first. They affect the cost formula, the data to store and the platform priority.
2. Ask the project owner to confirm that all three platforms must ship in version 1.
3. Write the requirements.

## 11. Response to the QA review
- **Platforms:** The review says the input does not name them. The app idea does: "Platform: Android, Web, Desktop". I cited this instead of marking it as an assumption. The offline target now depends on the platforms confirmed in section 10, because of the 3-week risk.
- **Location:** The review says the input gives no country. The app idea does: "in the Philippines". I cited this and kept it as a fact.
- **Lost details and forgotten questions:** The review is right. Both are now marked as assumptions, and questions 4 and 5 check them.