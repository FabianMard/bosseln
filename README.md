# Boßeln

A small Shiny app for a game of Boßeln.

- Type in all players and shuffle them randomly into Team Red and Team Blue.
- Tap the team whose ball lies further back. The app tells you which player throws next and counts every throw.
- About every fifth throw: SCHNAPS!
- GPS records the route you walk and puts a pin on an OpenStreetMap map for every throw.
- Throw distances for every team and player, and a GPX/CSV download of the route and throws.
- The game is saved in the browser, so a reload or a dropped connection doesn't lose it.

Run it locally with `shiny::runApp()`. The app is set up for Posit Connect Cloud with `manifest.json`.
