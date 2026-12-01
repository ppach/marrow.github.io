# Chart look for the whole book, matched to the site theme (theme/marrow.css): Warrior class tan, a darker brown,
# rage red, and slate greys for everything that isn't the point of the chart. Sourced once, in the Rage chapter's setup.

warrior <- c(
  ink   = "#1a1f36",  # titles
  text  = "#425466",  # axis titles, labels
  muted = "#697386",  # tick labels
  grid  = "#e9edf2",
  tan   = "#c69b6d",  # Warrior class colour
  brown = "#8f5a2a",  # Forever / the main series
  rage  = "#d1312a",  # rage bar red: the contrast or highlight series
  slate = "#5b6b8c"   # a calm third series
)

# Categorical series, in the order ggplot hands them out: rage red, steel blue, tan, dark brown, sage, ink, ember, mist.
# Spread in hue and lightness so six or more series stay apart; brown itself is kept for "Forever" in the manual scales.
warrior_qual <- c("#d1312a", "#4a6fa5", "#c69b6d", "#6b3f1c", "#7a9a6b", "#1a1f36", "#e08a5c", "#a7b4c6")

# Sequential: light parchment to deep brown (rage per second maps), and parchment through rage red (wait times)
warrior_seq  <- c("#f8f1e9", "#eedcc6", "#e2c39f", "#c69b6d", "#b27d4c", "#8f5a2a", "#6b3f1c", "#4a2a12")
warrior_heat <- c("#f8f1e9", "#e2c39f", "#d98a5f", "#d1312a", "#7a1c16")

theme_set(
  theme_minimal(base_size = 11) +
    theme(
      text             = element_text(colour = warrior[["text"]]),
      axis.text        = element_text(colour = warrior[["muted"]]),
      axis.title       = element_text(colour = warrior[["text"]]),
      plot.title       = element_text(colour = warrior[["ink"]], face = "bold"),
      strip.text       = element_text(colour = warrior[["ink"]], face = "bold"),
      legend.title     = element_text(colour = warrior[["ink"]]),
      panel.grid.major = element_line(colour = warrior[["grid"]], linewidth = 0.4),
      panel.grid.minor = element_blank(),
      plot.background  = element_rect(fill = "white", colour = NA)
    )
)

options(
  ggplot2.discrete.colour   = list(warrior_qual),
  ggplot2.discrete.fill     = list(warrior_qual),
  ggplot2.continuous.colour = function(...) scale_colour_gradientn(colours = warrior_seq, ...),
  ggplot2.continuous.fill   = function(...) scale_fill_gradientn(colours = warrior_seq, ...)
)
