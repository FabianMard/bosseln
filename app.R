library(shiny)
library(leaflet)

css <- "
html, body { -webkit-text-size-adjust: 100%; }
body { font-family: system-ui, -apple-system, sans-serif; background: #fafafa; }
.container-fluid { max-width: 520px; margin: auto; padding: 8px 12px 30px; }
h1.title { font-size: 1.8em; font-weight: 800; text-align: center; margin: 6px 0 10px; }
button, .btn { touch-action: manipulation; -webkit-tap-highlight-color: transparent; }
.btn-lg { padding: 14px; font-size: 1.15em; border-radius: 12px; margin-top: 6px; }
.btn-team { width: 100%; min-height: 96px; font-size: 1.5em; font-weight: 800; color: white !important;
            border: none; border-radius: 16px; margin-bottom: 10px; box-shadow: 0 3px 0 rgba(0,0,0,.25); }
.btn-team:active { transform: translateY(2px); box-shadow: 0 1px 0 rgba(0,0,0,.25); }
.btn-red  { background: #d62828; } .btn-red:hover, .btn-red:focus  { background: #c02323; }
.btn-blue { background: #1d4ed8; } .btn-blue:hover, .btn-blue:focus { background: #1a45c2; }
.next { font-size: 0.65em; font-weight: 500; display: block; opacity: 0.95; margin-top: 2px; }
.now { text-align: center; font-size: 1.25em; padding: 12px; border-radius: 12px; margin: 0 0 6px; background: #fff; border: 1px solid #e5e5e5; }
.hint { text-align: center; color: #777; font-size: 0.9em; margin: 4px 0 8px; }
.score { display: flex; gap: 10px; text-align: center; margin-bottom: 10px; }
.score div { flex: 1; padding: 8px; border-radius: 12px; color: white; font-size: 1em; }
.score b { font-size: 1.9em; display: block; line-height: 1.1; }
.teams-box { display: flex; gap: 14px; background: #fff; border: 1px solid #e5e5e5; border-radius: 12px; padding: 8px 12px 10px; margin-bottom: 10px; }
.row-btns { display: flex; gap: 10px; }
.row-btns .btn { flex: 1; padding: 12px; border-radius: 10px; font-size: 1em; }
details { background: #fff; border: 1px solid #e5e5e5; border-radius: 12px; padding: 10px 12px; margin-top: 10px; }
summary { font-weight: 600; font-size: 1.05em; cursor: pointer; }
details table { width: 100%; margin-top: 8px; }
textarea, input { font-size: 16px !important; }  /* prevents iOS zoom on focus */
.schnaps { text-align: center; padding: 10px 0; }
.schnaps .big { font-size: 2.6em; font-weight: 900; color: #e67e00; letter-spacing: 2px; animation: wobble .6s ease-in-out 3; }
.schnaps .glass { font-size: 4em; }
.schnaps .who { font-size: 1.4em; margin-top: 10px; }
@keyframes wobble { 0%,100% { transform: rotate(0); } 25% { transform: rotate(-6deg) scale(1.1); } 75% { transform: rotate(6deg) scale(1.1); } }
.gps { text-align: center; font-size: 0.85em; color: #555; margin: 0 0 8px; }
.gps.bad { color: #c02323; font-weight: 600; }
#map { border-radius: 12px; border: 1px solid #e5e5e5; margin-bottom: 10px; }
.dl { display: flex; gap: 10px; margin-top: 8px; } .dl .btn { flex: 1; border-radius: 10px; }
.conn-lost { position: fixed; left: 0; right: 0; top: 0; z-index: 99999; background: #e67e00; color: white;
             text-align: center; padding: 10px; font-weight: 600; }
.nav-pills { display: flex; margin-bottom: 10px; background: #fff; border: 1px solid #e5e5e5; border-radius: 12px; padding: 4px; }
.nav-pills > li { flex: 1; text-align: center; float: none; }
.nav-pills > li > a { padding: 10px 4px; border-radius: 9px; font-weight: 600; color: #333; }
.nav-pills > li.active > a, .nav-pills > li.active > a:hover, .nav-pills > li.active > a:focus { background: #333; color: #fff; }
.stats h4 { font-weight: 700; margin: 16px 0 6px; }
.stats table { width: 100%; background: #fff; }
.finish-btn { width: 100%; margin-top: 10px; padding: 12px; border-radius: 10px; font-weight: 600; }
.report h4 { font-weight: 700; margin: 16px 0 6px; }
.rep-head { text-align: center; margin: 4px 0 10px; }
.rep-head h2 { margin: 2px 0; font-weight: 800; font-size: 1.7em; }
.rep-head p, .rep-head small { color: #666; margin: 0; }
.tboxes { display: flex; gap: 8px; margin-bottom: 10px; }
.tbox { flex: 1; border-radius: 10px; padding: 8px 10px; font-size: .9em; }
.tbox b { font-size: 1.4em; display: block; }
.tbox.red { background: #FCEBEB; color: #791F1F; } .tbox.blue { background: #E6F1FB; color: #0C447C; }
.kpis { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 6px; }
.kpi { background: #fff; border: 1px solid #e5e5e5; border-radius: 10px; padding: 6px 4px; text-align: center; font-size: .8em; color: #666; }
.kpi b { display: block; font-size: 1.35em; color: #222; }
.awards { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 8px; }
.award { background: #fff; border: 1px solid #e5e5e5; border-radius: 10px; padding: 8px 10px; font-size: .85em; color: #666; }
.award b { display: block; font-size: 1.15em; color: #222; }
.report table { width: 100%; background: #fff; }
@media print {
  .nav-pills, .no-print, .shiny-notification, .leaflet-control-zoom { display: none !important; }
  body { background: #fff; }
}
.modal-dialog { margin: 15vh 12px; } @media (min-width: 600px) { .modal-dialog { margin: 15vh auto; } }
"

# Distance in metres between two lat/lng points (haversine)
geo_dist <- function(lat1, lng1, lat2, lng2) {
  r <- pi / 180
  a <- sin((lat2 - lat1) * r / 2)^2 + cos(lat1 * r) * cos(lat2 * r) * sin((lng2 - lng1) * r / 2)^2
  2 * 6371000 * asin(sqrt(pmin(1, a)))
}

# Distance of each throw = from where it was thrown to where that team throws next
# (the next thrower stands where the ball landed). The latest throw of each team is NA.
throw_dist <- function(log) {
  d <- rep(NA_real_, nrow(log))
  for (i in seq_len(nrow(log))) {
    j <- which(log$team == log$team[i] & seq_len(nrow(log)) > i)[1]
    if (!is.na(j)) d[i] <- geo_dist(log$lat[i], log$lng[i], log$lat[j], log$lng[j])
  }
  round(d)
}

# Browser GPS: watchPosition sends fixes to Shiny as input$gps. Started by the
# tap on "Start game" (a user gesture, needed for the permission prompt on phones).
# A screen wake lock keeps the phone awake, because phones pause GPS in web
# pages when the screen is off.
gps_js <- "
(function() {
  var watchId = null, wakeLock = null, lastFix = 0, poller = null;
  var opts = {enableHighAccuracy: true, maximumAge: 5000, timeout: 20000};
  function send(p) {
    lastFix = Date.now();
    Shiny.setInputValue('gps', {lat: p.coords.latitude, lng: p.coords.longitude,
                                acc: p.coords.accuracy, t: p.timestamp}, {priority: 'event'});
  }
  // code 1 = permission denied, 2 = position unavailable, 3 = timeout
  function fail(e) {
    Shiny.setInputValue('gps_error', {code: e.code || 0, msg: e.message || 'GPS error'},
                        {priority: 'event'});
  }
  async function lock() {
    try {
      if ('wakeLock' in navigator && document.visibilityState === 'visible')
        wakeLock = await navigator.wakeLock.request('screen');
    } catch (e) {}
  }
  function start(restart) {
    if (!('geolocation' in navigator)) { fail({code: 2, message: 'GPS not supported by this browser'}); return; }
    if (!window.isSecureContext) { fail({code: 2, message: 'GPS needs an https:// address'}); return; }
    if (restart && watchId !== null) { navigator.geolocation.clearWatch(watchId); watchId = null; }
    // a one-off request first: on some phones this is what shows the permission prompt
    navigator.geolocation.getCurrentPosition(send, fail, opts);
    if (watchId === null) watchId = navigator.geolocation.watchPosition(send, fail, opts);
    // if the watch stalls (happens on some phones), ask again every 15 s
    if (poller === null) poller = setInterval(function() {
      if (Date.now() - lastFix > 15000) navigator.geolocation.getCurrentPosition(send, fail, opts);
    }, 15000);
    lock();
  }
  window.bosselnStartGPS = start;
  document.addEventListener('visibilitychange', function() {
    // phones often stop the GPS watch while the screen is off: restart it on return
    if (document.visibilityState === 'visible' && watchId !== null) start(true);
  });
  $(document).on('click', '#start, .gps-btn', function() { start(this.id !== 'start'); });

  // ---- Share the report (phone share sheet, else copy to clipboard) ----
  window.bosselnShare = function() {
    var t = document.getElementById('report_text').dataset.text;
    if (navigator.share) navigator.share({title: 'Bo\u00DFeln report', text: t}).catch(function() {});
    else if (navigator.clipboard) navigator.clipboard.writeText(t).then(function() { alert('Report copied'); });
  };

  // ---- Save the game in the browser (localStorage) ----
  var handlersAdded = false;
  $(document).on('shiny:connected', function() {
    if (!handlersAdded) {
      Shiny.addCustomMessageHandler('save_state', function(s) {
        try { localStorage.setItem('bosseln_state', s); } catch (e) {}
      });
      Shiny.addCustomMessageHandler('gps_start', function(x) { start(); });
      handlersAdded = true;
    }
    var s = null;
    try { s = localStorage.getItem('bosseln_state'); } catch (e) {}
    Shiny.setInputValue('restore', s || '', {priority: 'event'});
  });

  // ---- Connection lost: reload once online again; the saved game is restored ----
  $(document).on('shiny:disconnected', function() {
    var b = document.createElement('div');
    b.className = 'conn-lost';
    b.textContent = 'Connection lost \u2013 reconnecting\u2026 (game is saved)';
    document.body.appendChild(b);
    (function tryReload() {
      if (navigator.onLine) setTimeout(function() { location.reload(); }, 2000);
      else setTimeout(tryReload, 3000);
    })();
  });
})();
"

parse_players <- function(x) {
  p <- trimws(unlist(strsplit(x, "[\n,]")))
  p[p != ""]
}

ui <- fluidPage(
  tags$head(
    tags$style(HTML(css)),
    tags$script(HTML(gps_js)),
    tags$meta(name = "viewport", content = "width=device-width, initial-scale=1, viewport-fit=cover"),
    tags$meta(name = "theme-color", content = "#d62828"),
    tags$meta(name = "mobile-web-app-capable", content = "yes"),
    tags$meta(name = "apple-mobile-web-app-capable", content = "yes")
  ),
  title = "Boßeln",
  h1(class = "title", "Boßeln"),
  uiOutput("main")
)

server <- function(input, output, session) {
  rv <- reactiveValues(
    started = FALSE,
    red = character(), blue = character(),
    log = data.frame(team = character(), player = character(), lat = numeric(),
                     lng = numeric(), time = as.POSIXct(character()), stringsAsFactors = FALSE),
    track = data.frame(lat = numeric(), lng = numeric(), time = as.POSIXct(character())),
    pos = NULL, gps_error = NULL, centered = FALSE, ready = FALSE,
    ptr = list(red = 1, blue = 1), finished = FALSE, schnaps = 0, schnaps_every = 5
  )
  team_dark <- c(red = "#791F1F", blue = "#0C447C")
  team_name <- function(tm) if (tm == "red") "Team Red" else "Team Blue"
  team_col <- c(red = "#d62828", blue = "#1d4ed8")

  n_throws <- function(team) sum(rv$log$team == team)
  # Throwing order: rv$ptr holds the roster position of the next thrower per team,
  # so players can be added or removed mid-game without scrambling the order.
  next_player <- function(team) {
    p <- rv[[team]]
    if (length(p) == 0) return(NA_character_)
    p[((rv$ptr[[team]] - 1) %% length(p)) + 1]
  }

  output$main <- renderUI({
    rv$ready  # re-render once a saved game has been restored
    if (!rv$started) {
      tagList(
        textAreaInput("names_in", "All players (one per line or comma-separated)",
                      value = isolate(paste(c(rv$red, rv$blue), collapse = "\n")),
                      rows = 8, width = "100%"),
        actionButton("shuffle", "Shuffle into teams", class = "btn-lg", width = "100%"),
        br(), br(),
        uiOutput("teams_preview"),
        actionButton("start", "Start game", class = "btn-primary btn-lg", width = "100%")
      )
    } else {
      # Static layout; only the small outputs inside update on each throw.
      tabsetPanel(
        id = "tabs", type = "pills",
        tabPanel(
          "\U0001F3AF Game", value = "game",
          uiOutput("now"),
          p(class = "hint", "Tap the team whose ball lies further back"),
          actionButton("throw_red", tagList("RED throws", uiOutput("next_red", inline = TRUE)),
                       class = "btn-team btn-red"),
          actionButton("throw_blue", tagList("BLUE throws", uiOutput("next_blue", inline = TRUE)),
                       class = "btn-team btn-blue"),
          uiOutput("score"),
          uiOutput("teams_game"),
          uiOutput("gps_status"),
          div(class = "row-btns",
              actionButton("undo", "\u21A9 Undo"),
              actionButton("edit_players", "\U0001F465 Players"),
              actionButton("settings", "⚙️", title = "Settings", style = "flex:0 0 52px"),
              actionButton("reset", "New game")),
          div(class = "row-btns", style = "margin-top:10px",
              actionButton("schnaps_now", "\U0001F943 Schnaps!", class = "finish-btn",
                           style = "margin-top:0; background:#fff4e5; border-color:#f0c080"),
              actionButton("finish", "\U0001F3C1 Finish game", class = "finish-btn", style = "margin-top:0"))
        ),
        tabPanel(
          "\U0001F5FA Map", value = "map",
          leafletOutput("map", height = "65vh"),
          div(class = "row-btns", style = "margin-top:10px",
              actionButton("map_me", "\U0001F4CD Follow me"),
              actionButton("map_all", "\U0001F5FA Whole route")),
          div(class = "dl",
              downloadButton("dl_gpx", "Route + pins (GPX)"),
              downloadButton("dl_csv", "Throws (CSV)"))
        ),
        tabPanel(
          "\U0001F4CA Stats", value = "stats",
          div(class = "stats",
              h4("Teams"),
              tableOutput("dist_team"),
              tags$small("A throw is measured from where it was thrown to where the same team throws next. ",
                         "The latest throw of each team has no distance yet."),
              h4("Players"),
              tableOutput("per_player"),
              h4("All throws"),
              tableOutput("log"))
        ),
        tabPanel(
          "\U0001F3C1 Report", value = "report",
          uiOutput("report")
        )
      )
    }
  })

  output$now <- renderUI({
    if (rv$finished)
      return(div(class = "now", "\U0001F3C1 Game finished \u00B7 ",
                 actionLink("show_report", "see report"), " \u00B7 ", actionLink("resume", "resume")))
    if (nrow(rv$log) == 0) return(div(class = "now", "Who throws first? Tap a team."))
    last <- rv$log[nrow(rv$log), ]
    div(class = "now", HTML(sprintf("Throw %d: <b style='color:%s'>%s</b> (%s)",
        nrow(rv$log), ifelse(last$team == "red", "#d62828", "#1d4ed8"),
        htmltools::htmlEscape(last$player), ifelse(last$team == "red", "Red", "Blue"))))
  })
  output$next_red  <- renderUI(span(class = "next", paste("next:", next_player("red"))))
  output$next_blue <- renderUI(span(class = "next", paste("next:", next_player("blue"))))
  output$score <- renderUI(div(class = "score",
    div(style = "background:#d62828", "Red throws", tags$b(n_throws("red"))),
    div(style = "background:#1d4ed8", "Blue throws", tags$b(n_throws("blue")))))

  # Team assignments during the game; next thrower in bold with an arrow
  output$teams_game <- renderUI({
    team_col <- function(team, name, col) {
      nxt <- next_player(team)
      div(style = sprintf("flex:1; border-top:4px solid %s;", col),
          tags$b(style = sprintf("color:%s", col), name),
          tags$ol(style = "padding-left:20px; margin:4px 0 0;",
                  lapply(rv[[team]], function(p)
                    if (p == nxt) tags$li(tags$b(p, " \u25C0")) else tags$li(p))))
    }
    div(class = "teams-box",
        team_col("red", "Team Red", "#d62828"),
        team_col("blue", "Team Blue", "#1d4ed8"))
  })

  # Random split into two teams of equal size (one extra player if odd).
  # The shuffled order within each team is the throwing order.
  shuffle_teams <- function() {
    nm <- unique(parse_players(input$names_in))
    if (length(nm) < 2) {
      showNotification("Enter at least two players.", type = "error")
      return(FALSE)
    }
    s <- sample(nm)
    half <- length(s) %/% 2
    a <- s[seq_len(half)]
    b <- s[-seq_len(half)]
    if (runif(1) < 0.5) { tmp <- a; a <- b; b <- tmp }  # random team gets the extra player
    rv$red <- a
    rv$blue <- b
    rv$ptr <- list(red = 1, blue = 1)
    TRUE
  }

  observeEvent(input$shuffle, shuffle_teams())

  output$teams_preview <- renderUI({
    if (length(rv$red) == 0) return(NULL)
    team_box <- function(name, col, players)
      div(style = sprintf("flex:1; border:3px solid %s; border-radius:12px; padding:10px;", col),
          tags$b(style = sprintf("color:%s", col), sprintf("%s (%d)", name, length(players))),
          tags$ol(lapply(players, tags$li)))
    tagList(
      div(style = "display:flex; gap:10px;",
          team_box("Team Red", "#d62828", rv$red),
          team_box("Team Blue", "#1d4ed8", rv$blue)),
      p("List order = throwing order. Shuffle again if you don't like it.",
        style = "color:#666; text-align:center; margin-top:6px")
    )
  })

  observeEvent(input$start, {
    # Shuffle automatically if not done yet or the name list changed since
    nm <- unique(parse_players(input$names_in))
    if ((length(nm) < 2 || !setequal(nm, c(rv$red, rv$blue))) && !shuffle_teams()) return()
    rv$started <- TRUE
  })

  # ---- GPS -----------------------------------------------------------------
  observeEvent(input$gps, {
    g <- input$gps
    g$received <- Sys.time()
    rv$pos <- g
    rv$gps_error <- NULL
    if (!rv$started || g$acc > 100) return()  # very rough fixes are not used for the route
    tr <- rv$track
    n <- nrow(tr)
    # only store a new route point after moving > 5 m (filters GPS jitter)
    if (n == 0 || geo_dist(tr$lat[n], tr$lng[n], g$lat, g$lng) > max(5, g$acc / 4))
      rv$track <- rbind(tr, data.frame(lat = g$lat, lng = g$lng, time = Sys.time()))
  })
  observeEvent(input$gps_error, {
    e <- input$gps_error
    # a timeout while fixes are still coming in is harmless: don't show it
    fresh <- !is.null(rv$pos) && difftime(Sys.time(), rv$pos$received, units = "secs") < 30
    if (isTRUE(e$code == 3) && fresh) return()
    rv$gps_error <- e
  })

  output$gps_status <- renderUI({
    btn <- function(label) tags$button(type = "button", class = "btn btn-default btn-sm gps-btn", label)
    e <- rv$gps_error
    if (!is.null(e)) {
      msg <- switch(as.character(e$code),
        "1" = "Location is blocked for this page. Allow location for this site in your browser (lock icon next to the address, or phone Settings \u2192 Privacy \u2192 Location for your browser), then tap the button.",
        "3" = "No GPS fix yet. Go outside, then tap the button.",
        paste("GPS problem:", e$msg))
      return(div(class = "gps bad", "\U0001F4CD ", msg, br(), btn("Enable GPS")))
    }
    g <- rv$pos
    if (is.null(g)) return(div(class = "gps", "\U0001F4CD GPS is off. ", btn("Enable GPS")))
    tr <- rv$track
    len <- if (nrow(tr) > 1) sum(geo_dist(head(tr$lat, -1), head(tr$lng, -1), tr$lat[-1], tr$lng[-1])) else 0
    weak <- if (g$acc > 100) " (weak signal)" else ""
    div(class = "gps", sprintf("\U0001F4CD GPS on \u00B1%d m%s \u00B7 route %.2f km \u00B7 keep this page open",
                               round(g$acc), weak, len / 1000))
  })

  # ---- Map (OpenStreetMap tiles) ---------------------------------------------
  add_osm <- function(m) addTiles(m, urlTemplate = "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
    attribution = '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
    options = tileOptions(maxZoom = 19))
  draw_map <- function(m, tr, lg) {
    m <- clearGroup(m, "route")
    m <- clearGroup(m, "pins")
    if (nrow(tr) >= 2)
      m <- addPolylines(m, lng = tr$lng, lat = tr$lat, group = "route",
                        color = "#333", weight = 4, opacity = 0.6)
    ok <- !is.na(lg$lat)
    if (any(ok)) {
      d <- throw_dist(lg)
      pins <- lg[ok, ]
      lab <- sprintf("#%d %s (%s)%s", which(ok), pins$player,
                     ifelse(pins$team == "red", "Red", "Blue"),
                     ifelse(is.na(d[ok]), "", sprintf(" \u2013 %d m", d[ok])))
      m <- addCircleMarkers(m, lng = pins$lng, lat = pins$lat, group = "pins",
                            radius = 8, stroke = TRUE, color = "white", weight = 2,
                            fillColor = unname(team_col[pins$team]), fillOpacity = 1,
                            label = lab, popup = htmltools::htmlEscape(lab))
    }
    m
  }

  output$map <- renderLeaflet({
    rv$started
    m <- leaflet() |>
      addTiles(urlTemplate = "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
               attribution = '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
               options = tileOptions(maxZoom = 19))
    g <- isolate(rv$pos)
    m <- if (is.null(g)) setView(m, lng = 10, lat = 51, zoom = 5) else setView(m, g$lng, g$lat, zoom = 17)
    draw_map(m, isolate(rv$track), isolate(rv$log))
  })

  observe({
    req(rv$started)
    draw_map(leafletProxy("map"), rv$track, rv$log)
  })

  # Current position (blue dot); zoom to it on the first fix of a game
  observe({
    g <- rv$pos
    req(rv$started, g)
    p <- leafletProxy("map") |> clearGroup("me") |>
      addCircleMarkers(lng = g$lng, lat = g$lat, group = "me", radius = 6,
                       color = "white", weight = 2, fillColor = "#0a84ff", fillOpacity = 1)
    if (!isolate(rv$centered)) {
      setView(p, g$lng, g$lat, zoom = 17)
      rv$centered <- TRUE
    }
  })

  # Map view: follows you (re-centres on each new GPS fix) until you tap
  # "Whole route"; "Follow me" switches following back on.
  follow <- reactiveVal(TRUE)
  observeEvent(rv$pos, {
    g <- rv$pos
    if (rv$started && follow() && isTRUE(rv$centered))
      leafletProxy("map") |> setView(g$lng, g$lat, zoom = if (is.null(input$map_zoom)) 17 else input$map_zoom)
  })
  observeEvent(input$map_me, {
    follow(TRUE)
    g <- rv$pos
    if (!is.null(g)) leafletProxy("map") |> setView(g$lng, g$lat, zoom = 17)
  })
  observeEvent(input$map_all, {
    follow(FALSE)
    lat <- c(rv$track$lat, rv$log$lat); lng <- c(rv$track$lng, rv$log$lng)
    ok <- !is.na(lat)
    if (any(ok)) leafletProxy("map") |>
      fitBounds(min(lng[ok]), min(lat[ok]), max(lng[ok]), max(lat[ok]), options = list(padding = c(20, 20)))
  })

  add_throw <- function(team) {
    if (rv$finished) {
      showNotification("The game is finished. Tap \u201Cresume\u201D to keep playing.", type = "warning")
      return()
    }
    player <- next_player(team)
    rv$ptr[[team]] <- (rv$ptr[[team]] %% length(rv[[team]])) + 1
    g <- rv$pos
    # pin at the latest position if it is less than 2 minutes old (any accuracy)
    fresh <- !is.null(g) && difftime(Sys.time(), g$received, units = "secs") < 120
    rv$log <- rbind(rv$log, data.frame(team = team, player = player,
                                       lat = if (fresh) g$lat else NA_real_,
                                       lng = if (fresh) g$lng else NA_real_,
                                       time = Sys.time(), stringsAsFactors = FALSE))
    # random SCHNAPS: on average every `schnaps_every` throws (0 = only manual)
    if (rv$schnaps_every > 0 && runif(1) < 1 / rv$schnaps_every) schnaps()
  }

  # Manual SCHNAPS button
  observeEvent(input$schnaps_now, schnaps())

  # Settings
  observeEvent(input$settings, {
    showModal(modalDialog(
      title = "Settings",
      sliderInput("schnaps_every", "Random SCHNAPS on average every … throws",
                  min = 0, max = 20, step = 1, value = rv$schnaps_every, width = "100%"),
      tags$small(style = "color:#666", "0 = no random SCHNAPS, only the manual button."),
      footer = modalButton("Done"), easyClose = TRUE, size = "s"
    ))
  })
  observeEvent(input$schnaps_every, rv$schnaps_every <- input$schnaps_every)

  schnaps <- function() {
    rv$schnaps <- rv$schnaps + 1
    who <- "EVERYONE drinks!"
    showModal(modalDialog(
      div(class = "schnaps",
          div(class = "glass", "\U0001F943"),
          div(class = "big", "SCHNAPS!"),
          div(class = "who", who)),
      footer = actionButton("prost", "Prost! \U0001F37B", class = "btn-warning btn-lg", width = "100%"),
      easyClose = TRUE, size = "s"
    ))
  }
  observeEvent(input$prost, removeModal())
  observeEvent(input$throw_red, add_throw("red"))
  observeEvent(input$throw_blue, add_throw("blue"))

  observeEvent(input$undo, {
    n <- nrow(rv$log)
    if (n == 0) return()
    last <- rv$log[n, ]
    i <- match(last$player, rv[[last$team]])
    if (!is.na(i)) rv$ptr[[last$team]] <- i  # that player is up again
    rv$log <- rv$log[-n, , drop = FALSE]
  })

  # ---- Add / remove players during the game ----------------------------------
  observeEvent(input$edit_players, {
    showModal(modalDialog(
      title = "Players",
      uiOutput("edit_players_ui"),
      textInput("new_player", NULL, placeholder = "New player name", width = "100%"),
      div(class = "row-btns",
          actionButton("add_red", "+ Team Red", class = "btn-team btn-red",
                       style = "min-height:0; font-size:1em; padding:10px"),
          actionButton("add_blue", "+ Team Blue", class = "btn-team btn-blue",
                       style = "min-height:0; font-size:1em; padding:10px")),
      footer = modalButton("Done"), easyClose = TRUE, size = "s"
    ))
  })

  output$edit_players_ui <- renderUI({
    col <- function(team, name) {
      nxt <- next_player(team)
      div(style = sprintf("flex:1; border-top:4px solid %s;", team_col[[team]]),
          tags$b(style = sprintf("color:%s", team_col[[team]]), name),
          lapply(rv[[team]], function(pl) {
            js <- sprintf("Shiny.setInputValue('remove_player', %s, {priority: 'event'})",
                          jsonlite::toJSON(list(team = team, name = pl), auto_unbox = TRUE))
            div(style = "display:flex; align-items:center; justify-content:space-between; padding:4px 0; border-bottom:1px solid #eee;",
                span(if (identical(pl, nxt)) tags$b(pl, " \u25C0") else pl),
                tags$button(type = "button", class = "btn btn-default btn-xs", onclick = js,
                            title = paste("Remove", pl), "\u2715"))
          }))
    }
    div(class = "teams-box", style = "border:none; padding:0;",
        col("red", "Team Red"), col("blue", "Team Blue"))
  })

  add_player <- function(team) {
    nm <- trimws(input$new_player)
    if (nm == "") return()
    if (nm %in% c(rv$red, rv$blue)) {
      showNotification(sprintf("%s is already playing.", nm), type = "warning")
      return()
    }
    rv[[team]] <- c(rv[[team]], nm)  # joins at the end of the throwing order
    updateTextInput(session, "new_player", value = "")
  }
  observeEvent(input$add_red, add_player("red"))
  observeEvent(input$add_blue, add_player("blue"))

  observeEvent(input$remove_player, {
    team <- input$remove_player$team
    nm <- input$remove_player$name
    roster <- rv[[team]]
    i <- match(nm, roster)
    if (is.na(i)) return()
    if (length(roster) == 1) {
      showNotification("A team needs at least one player.", type = "warning")
      return()
    }
    ptr <- rv$ptr[[team]]
    rv[[team]] <- roster[-i]
    # keep the same person up next (or the one after a removed next thrower)
    if (i < ptr) ptr <- ptr - 1
    if (ptr > length(roster) - 1) ptr <- 1
    rv$ptr[[team]] <- ptr
  })

  observeEvent(input$reset, {
    showModal(modalDialog(
      "Start a new game? All throws will be lost.",
      footer = tagList(
        modalButton("Cancel"),
        actionButton("reset_same", "Same players"),
        actionButton("reset_new", "New players", class = "btn-danger")
      )
    ))
  })
  clear_game <- function() {
    rv$ptr <- list(red = 1, blue = 1)
    rv$finished <- FALSE
    rv$schnaps <- 0
    rv$log <- rv$log[0, ]
    rv$track <- rv$track[0, ]
    rv$centered <- FALSE
  }
  observeEvent(input$reset_same, {
    clear_game()
    removeModal()
  })
  observeEvent(input$reset_new, {
    clear_game()
    rv$started <- FALSE
    removeModal()
  })

  player_table <- reactive({
    lg <- rv$log
    lg$dist <- throw_dist(lg)
    one <- function(tm, p) {
      x <- lg[lg$team == tm & lg$player == p, ]
      d <- x$dist[!is.na(x$dist)]
      data.frame(Team = if (tm == "red") "Red" else "Blue", Player = p, Throws = nrow(x),
                 `Avg m` = if (length(d)) round(mean(d)) else NA,
                 `Best m` = if (length(d)) max(d) else NA, check.names = FALSE)
    }
    players <- function(tm) unique(c(rv[[tm]], lg$player[lg$team == tm]))
    d <- do.call(rbind, c(lapply(players("red"), function(p) one("red", p)),
                          lapply(players("blue"), function(p) one("blue", p))))
    d[order(-ifelse(is.na(d$`Avg m`), -1, d$`Avg m`)), ]
  })
  output$per_player <- renderTable(player_table(), rownames = FALSE, na = "", digits = 0)
  output$rank_players <- renderTable({
    d <- player_table()
    cbind(`#` = seq_len(nrow(d)), d)
  }, rownames = FALSE, na = "", digits = 0)

  # ---- Finish game / report ---------------------------------------------------
  observeEvent(input$finish, {
    n <- table(factor(rv$log$team, c("red", "blue")))
    showModal(modalDialog(
      title = "Finish the game?",
      sprintf("Red %d throws, Blue %d throws. Fewer throws wins.", n[["red"]], n[["blue"]]),
      footer = tagList(modalButton("Cancel"),
                       actionButton("finish_ok", "Finish game", class = "btn-primary")),
      easyClose = TRUE, size = "s"
    ))
  })
  observeEvent(input$finish_ok, {
    rv$finished <- TRUE
    removeModal()
    updateTabsetPanel(session, "tabs", selected = "report")
  })
  observeEvent(input$show_report, updateTabsetPanel(session, "tabs", selected = "report"))
  observeEvent(input$resume, rv$finished <- FALSE)

  # the route updates every few metres; the report only needs it every 30 s
  track_slow <- throttle(reactive(rv$track), 30000)

  report <- reactive({
    lg <- rv$log; tr <- track_slow()
    lg$dist <- throw_dist(lg)
    lg$i <- seq_len(nrow(lg))
    n <- c(red = sum(lg$team == "red"), blue = sum(lg$team == "blue"))
    avg <- sapply(c("red", "blue"), function(tm) {
      d <- lg$dist[lg$team == tm & !is.na(lg$dist)]
      if (length(d)) round(mean(d)) else NA
    })
    walked <- if (nrow(tr) > 1) sum(geo_dist(head(tr$lat, -1), head(tr$lng, -1), tr$lat[-1], tr$lng[-1])) else 0
    dur <- if (nrow(lg) > 1) as.numeric(difftime(max(lg$time), min(lg$time), units = "mins")) else 0
    m <- lg[!is.na(lg$dist), ]
    longest <- if (nrow(m)) m[which.max(m$dist), ] else NULL
    shortest <- if (nrow(m)) m[which.min(m$dist), ] else NULL
    cons <- NULL  # smallest spread among players with at least 3 measured throws
    if (nrow(m)) {
      s <- do.call(rbind, lapply(split(m, paste(m$team, m$player)), function(x)
        if (nrow(x) >= 3) data.frame(player = x$player[1], sd = sd(x$dist)) else NULL))
      if (!is.null(s) && nrow(s)) cons <- s[which.min(s$sd), ]
    }
    # Race: metres covered by each team after its 1st, 2nd, ... throw (sum of its
    # measured throws). Compared at equal throw counts, the higher line is ahead.
    race <- NULL
    lead <- NULL
    cum <- lapply(c(red = "red", blue = "blue"), function(tm) cumsum(lg$dist[lg$team == tm & !is.na(lg$dist)]))
    if (length(cum$red) && length(cum$blue)) {
      race <- cum
      k <- min(length(cum$red), length(cum$blue))
      lead <- data.frame(throw = seq_len(k), lead = cum$red[seq_len(k)] - cum$blue[seq_len(k)])
    }
    comeback <- NULL  # biggest deficit the team that ended up ahead turned around
    if (!is.null(lead)) {
      ahead <- sign(tail(lead$lead, 1))
      worst <- min(lead$lead * ahead)
      if (ahead != 0 && worst < 0) comeback <- list(team = if (ahead > 0) "red" else "blue", from = round(-worst))
    }
    list(lg = lg, tr = tr, n = n, avg = avg, walked = walked, dur = dur, longest = longest,
         shortest = shortest, cons = cons, race = race, lead = lead, comeback = comeback)
  })

  output$report <- renderUI({
    r <- report()
    n <- r$n
    w <- if (n[["red"]] < n[["blue"]]) "red" else if (n[["blue"]] < n[["red"]]) "blue" else "draw"
    other <- function(tm) if (tm == "red") "blue" else "red"
    top <- if (!rv$finished) {
      div(class = "rep-head", tags$small("Live report \u2013 tap \u201CFinish game\u201D for the final result"))
    } else if (w == "draw") {
      div(class = "rep-head", h2("Draw"), p(sprintf("Both teams needed %d throws", n[["red"]])))
    } else {
      div(class = "rep-head", tags$small("Winner"),
          h2(style = sprintf("color:%s", team_dark[[w]]), "\U0001F3C6 ", team_name(w)),
          p(sprintf("reached the finish in %d throws, %s needed %d", n[[w]],
                    if (w == "red") "Blue" else "Red", n[[other(w)]])))
    }
    tbox <- function(tm) div(class = paste("tbox", tm), div(team_name(tm)),
      tags$b(sprintf("%d throws", n[[tm]])),
      div(if (is.na(r$avg[[tm]])) "\u2013" else sprintf("\u00D8 %d m per throw", r$avg[[tm]])))
    kpi <- function(label, value) div(class = "kpi", div(label), tags$b(value))
    dur <- if (r$dur >= 60) sprintf("%dh %02dm", as.integer(r$dur %/% 60), as.integer(round(r$dur %% 60)))
           else sprintf("%d min", as.integer(round(r$dur)))
    award <- function(icon, label, value) if (!is.null(value)) div(class = "award", div(icon, " ", label), tags$b(value))
    awards <- tagList(
      award("\U0001F680", "Throw of the day",
            if (!is.null(r$longest)) sprintf("%s \u00B7 %d m", r$longest$player, r$longest$dist)),
      award("\U0001F3AF", "Most consistent",
            if (!is.null(r$cons)) sprintf("%s \u00B7 \u00B1%d m", r$cons$player, round(r$cons$sd))),
      award("\U0001F4A7", "Ditch champion",
            if (!is.null(r$shortest)) sprintf("%s \u00B7 %d m", r$shortest$player, r$shortest$dist)),
      award("\U0001F4C8", "Comeback",
            if (!is.null(r$comeback)) sprintf("%s \u00B7 from \u2212%d m",
                                              if (r$comeback$team == "red") "Red" else "Blue", r$comeback$from)))
    share_txt <- paste(c(
      paste("Bo\u00DFeln", format(Sys.Date(), "%d.%m.%Y")),
      if (rv$finished && w != "draw") sprintf("Winner: %s (%d vs %d throws)", team_name(w), n[[w]], n[[other(w)]])
      else sprintf("Red %d throws, Blue %d throws", n[["red"]], n[["blue"]]),
      sprintf("Walked %.1f km in %s", r$walked / 1000, dur),
      if (!is.null(r$longest)) sprintf("Throw of the day: %s, %d m", r$longest$player, r$longest$dist),
      if (!is.null(r$cons)) sprintf("Most consistent: %s (\u00B1%d m)", r$cons$player, round(r$cons$sd)),
      if (!is.null(r$shortest)) sprintf("Ditch champion: %s, %d m", r$shortest$player, r$shortest$dist),
      sprintf("Schnaps: %d\u00D7", rv$schnaps)), collapse = "\n")

    div(class = "report",
        top,
        div(class = "tboxes", tbox("red"), tbox("blue")),
        div(class = "kpis",
            kpi("Walked", sprintf("%.1f km", r$walked / 1000)),
            kpi("Duration", dur),
            kpi("Longest", if (is.null(r$longest)) "\u2013" else sprintf("%d m", r$longest$dist)),
            kpi("Schnaps", sprintf("%d\u00D7", rv$schnaps))),
        h4("Route"),
        leafletOutput("report_map", height = 260),
        h4("Who was ahead?"),
        tags$small("Distance covered after each throw. The higher line is ahead."),
        if (is.null(r$race)) p(style = "color:#777", "Not enough GPS data yet.")
        else plotOutput("lead_plot", height = 190),
        h4("Awards"),
        div(class = "awards", awards),
        h4("Players"),
        tableOutput("rank_players"),
        div(id = "report_text", `data-text` = share_txt, style = "display:none"),
        div(class = "row-btns no-print", style = "margin-top:14px",
            tags$button(type = "button", class = "btn btn-default", onclick = "bosselnShare()",
                        "\U0001F4E4 Share report"),
            tags$button(type = "button", class = "btn btn-default", onclick = "window.print()",
                        "\U0001F4C4 Save as PDF"))
    )
  })

  output$report_map <- renderLeaflet({
    r <- report()
    lg <- r$lg
    m <- draw_map(add_osm(leaflet()), r$tr, lg)
    if (!is.null(r$longest)) {  # highlight the longest throw
      i <- r$longest$i
      j <- which(lg$team == lg$team[i] & seq_len(nrow(lg)) > i)[1]
      m <- addPolylines(m, lng = c(lg$lng[i], lg$lng[j]), lat = c(lg$lat[i], lg$lat[j]),
                        color = team_dark[[lg$team[i]]], weight = 6, opacity = 0.9, dashArray = "8 6",
                        label = sprintf("Throw of the day: %s, %d m", lg$player[i], r$longest$dist))
    }
    lat <- c(r$tr$lat, lg$lat); lng <- c(r$tr$lng, lg$lng); ok <- !is.na(lat)
    if (any(ok)) fitBounds(m, min(lng[ok]), min(lat[ok]), max(lng[ok]), max(lat[ok]))
    else setView(m, lng = 10, lat = 51, zoom = 5)
  })

  output$lead_plot <- renderPlot({
    rc <- report()$race
    req(rc)
    par(mar = c(3, 3.2, 0.5, 0.5), mgp = c(1.9, 0.6, 0), las = 1, cex.axis = 0.85, bty = "n")
    xmax <- max(lengths(rc)); ymax <- max(unlist(rc)) / 1000
    plot(NA, xlim = c(0, xmax), ylim = c(0, ymax), xlab = "Throws", ylab = "km")
    grid(nx = NA, ny = NULL, col = "grey90", lty = 1)
    lines(c(0, seq_along(rc$red)), c(0, rc$red) / 1000, col = "#E24B4A", lwd = 2.5)
    lines(c(0, seq_along(rc$blue)), c(0, rc$blue) / 1000, col = "#378ADD", lwd = 2.5, lty = 2)
    legend("topleft", c("Red", "Blue"), col = c("#E24B4A", "#378ADD"), lwd = 2.5, lty = c(1, 2),
           bty = "n", cex = 0.85)
  }, res = 110)

  # ---- Save / restore the game in the browser ----------------------------------
  observe({
    req(rv$ready)
    lg <- rv$log; tr <- rv$track
    state <- list(
      started = rv$started, red = rv$red, blue = rv$blue,
      ptr = c(rv$ptr$red, rv$ptr$blue),
      finished = rv$finished, schnaps = rv$schnaps, schnaps_every = rv$schnaps_every,
      log = list(team = lg$team, player = lg$player, lat = lg$lat, lng = lg$lng,
                 time = as.numeric(lg$time)),
      track = list(lat = tr$lat, lng = tr$lng, time = as.numeric(tr$time))
    )
    session$sendCustomMessage("save_state",
      as.character(jsonlite::toJSON(state, auto_unbox = FALSE, digits = NA, na = "null")))
  })

  observeEvent(input$restore, {
    s <- tryCatch(jsonlite::fromJSON(input$restore), error = function(e) NULL)
    if (!is.null(s) && length(s$red) > 0 && length(s$blue) > 0) {
      num <- function(x) as.numeric(unlist(lapply(x, function(v) if (is.null(v)) NA else v)))
      tm <- function(x) as.POSIXct(num(x), origin = "1970-01-01")
      rv$red <- as.character(s$red)
      rv$blue <- as.character(s$blue)
      rv$ptr <- if (length(s$ptr) == 2) list(red = s$ptr[1], blue = s$ptr[2]) else
        list(red = sum(s$log$team == "red") %% length(rv$red) + 1,
             blue = sum(s$log$team == "blue") %% length(rv$blue) + 1)
      if (length(s$log$team))
        rv$log <- data.frame(team = as.character(s$log$team), player = as.character(s$log$player),
                             lat = num(s$log$lat), lng = num(s$log$lng), time = tm(s$log$time),
                             stringsAsFactors = FALSE)
      if (length(s$track$lat))
        rv$track <- data.frame(lat = num(s$track$lat), lng = num(s$track$lng), time = tm(s$track$time))
      rv$finished <- isTRUE(as.logical(s$finished))
      rv$schnaps <- if (length(s$schnaps)) as.numeric(s$schnaps) else 0
      if (length(s$schnaps_every)) rv$schnaps_every <- as.numeric(s$schnaps_every)
      if (isTRUE(s$started)) {
        rv$started <- TRUE
        session$sendCustomMessage("gps_start", TRUE)  # permission already granted
        showNotification(sprintf("Game restored (%d throws).", nrow(rv$log)), duration = 3)
      }
    }
    rv$ready <- TRUE
  }, once = TRUE)

  output$log <- renderTable({
    if (nrow(rv$log) == 0) return(NULL)
    dist <- throw_dist(rv$log)
    d <- data.frame(`#` = seq_len(nrow(rv$log)),
                    Team = ifelse(rv$log$team == "red", "Red", "Blue"),
                    Player = rv$log$player,
                    Metres = ifelse(is.na(dist), "", as.character(dist)),
                    check.names = FALSE)
    d[rev(seq_len(nrow(d))), ]
  }, rownames = FALSE)

  output$dist_team <- renderTable({
    lg <- rv$log
    lg$dist <- throw_dist(lg)
    do.call(rbind, lapply(c("red", "blue"), function(tm) {
      x <- lg[lg$team == tm & !is.na(lg$dist), ]
      best <- if (nrow(x)) x[which.max(x$dist), ] else NULL
      data.frame(Team = if (tm == "red") "Red" else "Blue",
                 Measured = nrow(x),
                 `Total m` = if (nrow(x)) sum(x$dist) else NA,
                 `Avg m` = if (nrow(x)) round(mean(x$dist)) else NA,
                 Longest = if (nrow(x)) sprintf("%d m (%s)", best$dist, best$player) else "",
                 check.names = FALSE)
    }))
  }, rownames = FALSE, na = "", digits = 0)

  # ---- Downloads -------------------------------------------------------------
  stamp <- function() format(Sys.time(), "%Y-%m-%d_%H%M")
  iso <- function(t) format(t, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  output$dl_gpx <- downloadHandler(
    filename = function() paste0("bosseln_", stamp(), ".gpx"),
    content = function(file) {
      lg <- rv$log; tr <- rv$track
      dist <- throw_dist(lg)
      esc <- htmltools::htmlEscape
      ok <- which(!is.na(lg$lat))
      wpt <- sprintf('  <wpt lat="%.7f" lon="%.7f"><time>%s</time><name>%s</name><desc>%s</desc></wpt>',
                     lg$lat[ok], lg$lng[ok], iso(lg$time[ok]),
                     esc(sprintf("#%d %s %s", ok, ifelse(lg$team[ok] == "red", "Red", "Blue"), lg$player[ok])),
                     ifelse(is.na(dist[ok]), "", paste(dist[ok], "m")))
      trk <- sprintf('      <trkpt lat="%.7f" lon="%.7f"><time>%s</time></trkpt>',
                     tr$lat, tr$lng, iso(tr$time))
      con <- file(file, "w", encoding = "UTF-8")
      on.exit(close(con))
      writeLines(c('<?xml version="1.0" encoding="UTF-8"?>',
                   '<gpx version="1.1" creator="Bosseln app" xmlns="http://www.topografix.com/GPX/1/1">',
                   if (length(ok)) wpt,
                   '  <trk><name>Bosseln route</name><trkseg>', if (nrow(tr)) trk,
                   '  </trkseg></trk>', '</gpx>'), con)
    })
  output$dl_csv <- downloadHandler(
    filename = function() paste0("bosseln_throws_", stamp(), ".csv"),
    content = function(file) {
      lg <- rv$log
      lg$throw <- seq_len(nrow(lg))
      lg$distance_m <- throw_dist(lg)
      lg$time <- format(lg$time, "%Y-%m-%d %H:%M:%S")
      write.csv(lg[, c("throw", "team", "player", "time", "lat", "lng", "distance_m")],
                file, row.names = FALSE, fileEncoding = "UTF-8")
    })
}

shinyApp(ui, server)
