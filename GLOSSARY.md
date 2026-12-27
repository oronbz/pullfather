# The Pullfather

A macOS menu bar app that shows the GitHub pull requests waiting on you and the ones you opened or are assigned to, kept fresh enough to trust at a glance.

## Language

### Sections

**Business**:
Open, non-draft pull requests where your review is requested, either by name or through a team you belong to. With Include team favors turned off in Settings, a pull request whose only Review Request to you is a Team Review Request is left out, and so is left out of Count and brings no Arrival, even once the setting is back on; asking you by name brings it back.
_Avoid_: Review queue, inbox, to-review, review requests (as a section name)

**Favor**:
One pull request in Business.
_Avoid_: Review, request (for the pull request itself)

**Family**:
Open pull requests you authored or are assigned to, drafts included.
_Avoid_: Assigned, mine, my PRs (as section names)

**Count**:
The number shown next to the menu bar glyph: the size of Business by default, or of Family, or nothing, as the user chooses. Hidden when zero.
_Avoid_: Badge, counter

### Review

**Review Request**:
A pending ask for your review on a pull request. It ends when you submit a review, the author withdraws it, or you remove yourself from it.

**Team Review Request**:
A Review Request that reaches you through a team you belong to rather than by name.

**Review State**:
Whose move it is on a Family pull request, the first that holds of: Re-requested, when anyone asked a person or team for review after the first Feedback from a person and after the latest Feedback that still stands, which is every decision and every comment on a thread still unresolved (asking a bot doesn't count, and a request later withdrawn still does); Changes requested, when a reviewer's latest decision asks for changes; Commented, when an unresolved review thread has a comment from anyone but you, bots and the author of a pull request assigned to you included; Approved; or none. Where the base branch requires reviews, GitHub's own decision says whether it is Approved or Changes requested. An approval GitHub dismissed counts as none.

**Answer**:
What other reviewers have already said on a Favor, the first that holds of: Changes requested, when another reviewer's latest decision asks for changes; Commented, when an unresolved review thread has a comment from another reviewer; Approved; or none. Your own reviews, the author's and bots' don't count, and neither does an approval GitHub dismissed or a summary-only Commented review. A review counts whether it came before or after the Review Request to you. It names only the reviewers who said it, most recent first.
_Avoid_: Review State (Family only), status

**Feedback**:
An approval, a request for changes or a dismissed review, dated when it was submitted, or a comment on a review thread by anyone but you, dated when its review was submitted. A summary-only Commented review is not Feedback, so a bot re-reviewing a push without new comments doesn't end Re-requested. Only a pull request's 50 newest threads and each one's 20 newest comments are read.

**Checks**:
The combined CI result on a pull request's latest commit: passing, running, or failing.
_Avoid_: Build, CI status, pipeline

**Auto-merge**:
GitHub's setting that merges a pull request by itself once its required reviews and Checks pass. A Family pull request with it on shows an Auto-merge icon after its Review State.
_Avoid_: Merge queue

**Main Action**:
What GitHub's own main button would do on a Family pull request, offered in its row's context menu, the first that holds of: Ready for review on a draft; Disable auto-merge when Auto-merge is on; a merge, when GitHub would accept one from you now, even with Checks it doesn't require failing or running; or Enable auto-merge. Greyed out when GitHub doesn't let you do it. A merge uses the merge method GitHub would pick for you there, asks first, and is limited to the commit the last Sync saw; it is never offered where the base branch has a merge queue or only an administrator could bypass its rules.
_Avoid_: CTA, next step

**Line Changes**:
The lines a pull request adds and removes across its whole diff, shown as +added −removed.
_Avoid_: Diff size, diffstat

### Time

**Waiting Time**:
How long a Favor has waited since the most recent Review Request to you or your team; a re-request restarts it.
_Avoid_: Age

**Last Activity**:
How long since a Family pull request was last updated.
_Avoid_: Age

### Sync

**Sync**:
One refresh of Business, Family and Count together from GitHub, so they never disagree.
_Avoid_: Poll, fetch, reload

**Arrival**:
A Review Request in Business that the app has not seen before this session. A pull request coming back to Business under the same Review Request, after GitHub left it out of a Sync, is not one; a re-request is.

**Verdict**:
A Family pull request's Review State changing to Approved, Changes requested or Commented since the last Review State seen for it this session. Re-requested is the author's own move, so it is never a Verdict. A pull request new to Family brings no Verdict, and losing a Review State is not one.
_Avoid_: Reaction, review update

### Appearance

**Theme**:
The palette the popover and Settings use: Noir (dark, the default), Bone (light), or System, which follows the macOS light/dark setting.
_Avoid_: Dark mode, light mode (as setting names)
