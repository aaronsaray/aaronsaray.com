---
title: "Open Recent Zed Projects from Spotlight"
date: "2026-12-25"
tags:
  - macos
  - scripting
  - ide-and-web-dev-tools
draft: true
---
I'm used to opening my VS Code projects with a Raycast extension. But I've been working in [Zed](https://zed.dev), too. And I'm doing that on a MacBook Neo that doesn't have Raycast on it.

So how do I get a list of my recent projects with just Spotlight? You can do it with Shortcuts. Here's how.

<!--more-->

If I had Raycast on that Mac, this would be easy. There's already [an extension for Zed](https://www.raycast.com/ewgenius/zed-recent-projects). But I don't, so I had to figure out how to get that list myself.

I started out by looking at the Zed command line tool. It'll open a project for you, but there's no option to list the most recent ones.

But I figured Zed had to store this information somewhere. It turns out it's in a SQLite database on my Mac. So, we can just go read it.

## Before You Start

There are two things to set up first:

* In Zed, open the command palette and run `cli: install cli binary`. This gives you the `zed` command.
* In the Shortcuts app, go to **Shortcuts > Settings**, click **Advanced**, and check **Allow Running Scripts**.

## Build the Shortcut

Create a new shortcut and name it something you'll remember to type. Mine is "Recent Zed Projects."

First, we need the list of projects:

* Add **Run Shell Script** and paste this in.

```sh
sqlite3 -readonly "$HOME/Library/Application Support/Zed/db/0-stable/db.sqlite" \
  "SELECT paths FROM workspaces
   WHERE remote_connection_id IS NULL AND paths LIKE '/%'
   ORDER BY timestamp DESC" |
while IFS= read -r p; do
  if [ -d "$p" ]; then echo "$p"; fi
done
```

This grabs your local projects with the newest one first. The loop at the end skips any folder that doesn't exist anymore.

The `-readonly` is important, too, because I don't want to accidentally alter Zed's internal database.

Now we need to pick one and open it:

* Add **Split Text** and split the script's output by new lines.
* Add **Choose from List** and give it the split text. This is the picker.
* Add another **Run Shell Script**. Set the input to the chosen item, change **Pass Input** to **as arguments**, and paste this in.

```sh
TMPDIR=$(getconf DARWIN_USER_TEMP_DIR) /usr/local/bin/zed --new "$1"
```

The `--new` is what gets you a new window every time (be careful - this happens when that project is already open, too).

I set `TMPDIR` so that Zed gets the proper temp directory and doesn't absorb the one from Shortcuts.

Now, to use it, open Spotlight and start typing the name of the shortcut. When you run it, you'll get a list of your projects. It's a pick list, so it's not quite like Raycast. You don't get that super slick keyboard interface, and it doesn't get smarter from what you choose.

## This Might Break

Reading another app's database is a bit of a hack. Zed could definitely change this SQLite database from under me.

I'm ok with that. It can't hurt anything since it only reads, and if it breaks, I'll go fix the query. I wouldn't ship this to a client. But for something that saves me a few seconds each time? Absolutely!
