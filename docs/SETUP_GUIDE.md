# Setup Guide (Stage 1)

This guide gets Mob Town running on your Windows PC and your Android phone, and sets up Godot so you can open the project yourself. You never need to write code.

You'll do three things:

1. Play the game on Windows (2 minutes).
2. Play the game on your phone (5 minutes).
3. Install Godot and GitHub Desktop so you can open the project (15 minutes, optional but recommended).

---

## Part 1: Play on Windows

1. Go to the Releases page: <https://github.com/TheBenPsych/Mob-Town/releases>
2. Under the newest release (v0.1.0), click **MobTown.exe** to download it.
3. Open your **Downloads** folder and double-click **MobTown.exe**.
4. Windows will probably show a blue box saying **"Windows protected your PC"**. This happens with any new program that isn't signed by a big company. Click **More info**, then **Run anyway**.

**What you should see:** a tall window with **MOB TOWN** in gold at the top, a status box ($500 cash, 100/100 health, Level 1, 10/10 Energy, 5/5 Stamina, 0/50 XP) and brown menu rows below.

Try these:
- Click **Missions**. You should see a "Opens in Stage 3" screen. Click **Back**.
- Press number keys **2** through **9**, **0** and **P**. Each opens a different tab.
- Press **Esc** to go back Home.
- Press **Enter**. A gold message says "No mission to repeat yet."
- Drag the window's edge to resize it. The layout should stretch to fit.

## Part 2: Play on your Android phone

1. On your **phone**, open the browser (Chrome) and go to <https://github.com/TheBenPsych/Mob-Town/releases>
2. Tap **MobTown.apk** under the newest release. It downloads (about 50-80 MB).
3. When it finishes, tap **Open** in the download message (or open the **Files** app → **Downloads** → **MobTown.apk**).
4. Android will say your browser isn't allowed to install apps. Tap **Settings**, turn on **Allow from this source**, then press back.
5. Tap **Install**. If **Google Play Protect** warns you about an unknown app, tap **More details** → **Install anyway**. (It warns because the app isn't from the Play Store. That's expected for a game we're building.)
6. Tap **Open**.

**What you should see:** the same gold-and-brown screen filling your phone. Tap a row to open a tab, and use your phone's **Back** gesture to return Home. Back from Home closes the game.

> When a new stage comes out, install the new APK the same way. It updates the existing app.

## Part 3: Install Godot and open the project (on Windows)

**Godot** is the free program that the game is built with. Installing it lets you open and run the project yourself.

### 3a. Install Godot 4.8

1. Go to <https://godotengine.org/download/windows/>
2. Click the big **Godot Engine** download (version **4.8**). Do **not** pick the ".NET" version.
3. Open the downloaded ZIP file and drag the **Godot_v4.8-stable_win64.exe** file onto your Desktop (or into a folder like `C:\Godot`). There's no installer. That file *is* Godot.

### 3b. Install GitHub Desktop and download the project

**GitHub Desktop** is a free app that copies the project from GitHub to your PC and keeps it up to date when I push changes.

1. Go to <https://desktop.github.com/> and click **Download for Windows**. Run the installer.
2. Sign in with your GitHub account (**TheBenPsych**).
3. Click **File** → **Clone repository**. Pick **TheBenPsych/Mob-Town** from the list.
4. Note the **Local path** it shows (usually `C:\Users\<you>\Documents\GitHub\Mob-Town`). Click **Clone**.

**To get my updates later:** open GitHub Desktop and click **Fetch origin**, then **Pull origin**.

### 3c. Open the project in Godot

1. Double-click **Godot_v4.8-stable_win64.exe**. The **Project Manager** opens.
2. Click **Import** (top left).
3. Browse to the Mob-Town folder from step 3b, select **project.godot**, and click **Open**, then **Import** (or **Import & Edit**).
4. The Godot editor opens. The first time, it takes a minute to import the fonts.
5. Press **F5** (or the ▶ Play button at the top right).

**What you should see:** the same Mob Town window as in Part 1.

---

## How builds work (no setup needed)

Every time I push changes to GitHub, GitHub's own computers run the tests and build both the Windows `.exe` and the Android `.apk`. You can see this on the **Actions** tab: <https://github.com/TheBenPsych/Mob-Town/actions>. A green check means everything passed.

When a stage is done, I publish a **Release** with both files, and you download them from the Releases page.

Because GitHub does the Android building, you **don't** need the Android SDK, Java (JDK) or a keystore yet. We'll set those up together in **Stage 9** (signed release builds), when you'll create your own private key for publishing. That key will never go into GitHub.

## If something goes wrong

- **The .exe won't start:** right-click it → **Properties** → if there's an **Unblock** checkbox at the bottom, tick it and click **OK**.
- **The APK won't install ("App not installed"):** uninstall any older Mob Town first, then try again.
- **Godot says the project is for a different version:** make sure you downloaded Godot **4.8**.
- Anything else: tell me what you see (a screenshot helps) and I'll fix it.
