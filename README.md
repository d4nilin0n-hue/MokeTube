# 📺 MokeTube (tvOS)

This is **MokeTube**. I built this because I wanted a clean, fast, and private way to watch YouTube on an Apple TV without all the trackers and annoying ads. 

It’s part of my bigger journey with **MokeOS**, trying to build better software that actually respects the user.

### What’s inside?
I used **SwiftUI** for the whole interface because I love how it handles the Apple TV focus engine (that thing where the buttons grow when you select them). 

On the technical side:
* **Invidious API:** It doesn't talk to Google directly. It uses public instances to get the data.
* **AVFoundation:** The video player is native, so it's smooth.
* **MVVM-ish:** I tried to keep the code organized so I don't go crazy looking for bugs later.

### The "Honest" Status
Let's be real: YouTube hates third-party clients. Sometimes the video won't load or the "instance" (the server getting the data) goes down. 
* If it doesn't play, it’s usually not the code—it’s just the "cat and mouse" game between Google and public scrapers. 
* I built this more as a **proof of concept** to show how to handle streaming and complex layouts on tvOS.

### 🚀 How to run it
1. Clone the repo.
2. Open it in **Xcode**.
3. Pick the **Apple TV Simulator**.
4. Hit **Run** (Cmd + R).
5. If a video doesn't load, try searching for another one or check if the instance in `YouTubeService.swift` is still alive.

*Feel free to mess with the code, open a PR, or just check out how I handled the TV UI!*
