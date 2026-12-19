# The style-gate video

The gate is judged by watching the app move, not by reading about it. This is
what is ready and what is missing.

## Ready

- `tool/make_clip.sh <frames-dir> <out.mp4> [fps]` turns a folder of captured
  frames into a clip: 780x1688, H.264, faststart. Tested end to end on four
  golden frames.
- The app has a route to walk: `/splash` opens on the wordmark, then onboarding
  or home by session; `/gallery` holds every component state and the three
  named motions.

## The capture spec

- Phone-shaped: 390x844 at 2x, so the clip is 780x1688.
- One frame every 100ms. The clip is written at 10fps because that is the rate
  the frames were actually taken at; claiming 60 would claim frames that were
  never captured.
- Per screen: arrive, hover a card, press a button, tab twice to show the ring,
  scroll once. Per motion: the stagger on the gallery's order list, the number
  roll with the badge pop, the splash underline.

## What is missing, and it is one thing

The cloud browser is a server-side Chrome on the other side of the network, so
it cannot reach a server running on this machine. The frames have to come from
a URL it can open, which means one of:

1. **Deploy the web build to his Firebase Hosting project.** `firebase.json` is
   already in the repository. This writes to his account, so it needs his OK,
   and it should go to a preview channel rather than the live site.
2. **A tunnel** from this machine to a public URL, which needs no account and
   leaves nothing behind, at the cost of a temporary public address.

Both are a decision for him, not for me. Until one is chosen, the clip can be
cut from golden frames, which shows layout and state but not motion.
