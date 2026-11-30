# Publishing Viking City on Roblox

You do this once. It takes about 15 minutes. You need Roblox Studio and the
two pictures from the `publish` folder: the icon (512 x 512) and the
thumbnail (1920 x 1080).

## 1. Get the newest game file

1. Click this link: [VikingCity.rbxl](https://github.com/hunterc50/viking-city/raw/claude/project-thread-ifpez8/VikingCity.rbxl). It downloads straight away.
2. Open your **Downloads** folder and double-click **VikingCity.rbxl**. Roblox Studio opens it.

## 2. Add the 3D models

The game file can't carry the 3D models by itself, because Roblox stores
imported models on your account. So you add them once, in Studio, before you
publish. Without this step the game uses its plain block models.

1. Download [VikingAssets.glb](https://github.com/hunterc50/viking-city/raw/claude/project-thread-ifpez8/meshes/VikingAssets.glb).
2. In Studio click **File**, then **Import 3D**, and pick **VikingAssets.glb**
   from your Downloads folder. Leave the settings as they are and click
   **Import**. Wait until it finishes (it can take a minute).
3. In the **Explorer** on the right, find **VikingAssets** (it is in
   **Workspace**). Drag it onto **ReplicatedStorage > Assets**.
4. Press **Play** to check: houses, trees and ships look like real 3D
   models. Press **Stop**.
5. Click **File > Save** so the models stay in your file.

Don't rename VikingAssets or anything inside it.

## 3. Publish it

1. In Studio click **File** (top left), then **Publish to Roblox**.
2. Choose **Create new experience** (or "New game").
3. Name: `Viking City`
4. Description (copy and paste):

   > Raise a Viking village by the fjord. Chop, mine and hunt, build longhouses
   > and farms, and grow your clan from Settler to King. Build longships, sink
   > raiders, storm rival holds and sail to Skerholm for the richest plunder.
   > Defend your village from warbands, and raid your friends' towns for loot.

5. Genre: **Strategy**. Devices: tick **Computer**, **Phone** and **Tablet**.
6. Click **Create**. Wait until Studio says it is published.

## 4. Set the server size to 8

The valley has 8 village plots, so one server must hold 8 players at most.

1. In Studio click **File**, then **Game Settings**.
2. Click **Places** on the left.
3. Next to the place, click the **three dots (...)**, then **Edit**.
4. Set **Max Players** to **8**. Click **Save**.

## 5. Let Studio test saving (optional)

Saving works on its own in the live game. This step only makes it work when
you press Play inside Studio too.

1. **File > Game Settings > Security**.
2. Switch on **Enable Studio Access to API Services**. Click **Save**.

## 6. Add the icon and thumbnail

1. Go to **create.roblox.com** and sign in.
2. Click **Creations**, then click **Viking City**.
3. On the left click **Configure**, then **Basic Info** (on some accounts it
   is just **Basic Info** on the left).
4. Under **Icon**, click the picture and pick **VikingCity-icon.png**.
5. Under **Thumbnails**, click **Add** and pick **VikingCity-thumbnail.png**.
6. Nice extra: add 2 or 3 screenshots from the game. Press Play in Studio,
   find a good view (your village, a longship, a raid) and press the
   **Print Screen** key, then paste into Paint and save.
7. Click **Save**.

## 7. Answer the maturity questions

Roblox will not make a game public before this.

1. Still on create.roblox.com in **Viking City**, click **Questionnaire**
   (under **Audience** or **Maturity & Compliance**) on the left.
2. Answer honestly. For this game: mild fantasy violence (axes, swords and
   bows, no blood), no romance, no gambling, nothing bought with real money.
3. Click **Submit**.

## 8. Make it public

1. On the left click **Audience** (or **Overview**).
2. Switch the game to **Public**. Click **Save**.
3. Open the game page on roblox.com (click **View on Roblox**) and press the
   green **Play** button. That is your live game. Share that page link with
   friends.

Only want friends for now? Leave it **Private** and in Studio go to
**File > Game Settings > Permissions**, add your friends by name and set them
to **Play**.

## Updating the game later

1. Download the newest **VikingCity.rbxl** again (step 1) and open it, and
   add the 3D models again (step 2). Or, easier: open your own saved file
   that already has the models, run **Start Viking City** and click
   **Plugins > Rojo > Connect** so the newest code flows in.
2. Click **File > Publish to Roblox** and pick the **Viking City** game you
   already made.
3. Players get the new version the next time they join. To push it to
   everyone right away, on the game page click the **three dots (...)** and
   **Shut Down All Servers**. Villages are saved first.
