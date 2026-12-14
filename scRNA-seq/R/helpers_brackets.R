# ==============================================================================
# helpers_brackets.R  -  Wilcoxon significance brackets drawn with plain ggplot2 layers
# (no dependency on ggpubr / ggsignif). Used by the violin figures.
#
#   wilcox_brackets(df, comparisons, hide_ns, ylim, levels_x, facet)
#     df           data.frame with columns `group` (x categories) and `value` (+ the facet column if `facet` is given)
#     comparisons  list of character pairs, e.g. list(c("Young control", "Young alcohol"), ...)
#     hide_ns      TRUE = do not draw brackets whose p-value is > 0.05
#     ylim         y-axis limits of the panel (NULL = automatic); the upper limit is raised if the brackets need more room
#     levels_x     order of the x categories (default: levels of df$group)
#     facet        name of the facet column in df when the plot is faceted (brackets are computed per facet)
#   returns a list of ggplot2 layers (+ coord_cartesian when ylim is given): add it to a plot with `+`.
# P-values are raw two-sided Wilcoxon rank-sum tests (stats::wilcox.test); stars: **** <=1e-4, *** <=1e-3, ** <=1e-2, * <=0.05, ns.
# ==============================================================================

wilcox_brackets <- function(df, comparisons, hide_ns = FALSE, ylim = NULL, levels_x = NULL, facet = NULL,
                            step = 0.09, gap = 0.03, tip = 0.012) {
  stopifnot(all(c("group", "value") %in% names(df)))
  lv <- if (is.null(levels_x)) levels(factor(df$group)) else levels_x
  df$group <- factor(as.character(df$group), levels = lv)
  rng <- range(df$value, na.rm = TRUE)
  yr  <- if (!is.null(ylim)) diff(ylim) else diff(rng)
  if (!is.finite(yr) || yr <= 0) yr <- 1
  stars_of <- function(p) {
    if (is.na(p)) "ns" else if (p <= 1e-4) "****" else if (p <= 1e-3) "***" else if (p <= 1e-2) "**" else if (p <= 0.05) "*" else "ns"
  }
  panels <- if (is.null(facet)) list(all = df) else split(df, as.character(df[[facet]]))
  seg <- list(); lab <- list()
  for (nm in names(panels)) {
    d <- panels[[nm]]
    k <- 0
    for (cm in comparisons) {
      a <- d$value[d$group == cm[1]]
      b <- d$value[d$group == cm[2]]
      a <- a[!is.na(a)]; b <- b[!is.na(b)]
      if (length(a) < 2 || length(b) < 2) next
      p <- suppressWarnings(stats::wilcox.test(a, b)$p.value)
      s <- stars_of(p)
      if (hide_ns && s == "ns") next
      k <- k + 1
      y  <- rng[2] + yr * (gap + (k - 1) * step)
      x1 <- match(cm[1], lv); x2 <- match(cm[2], lv)
      sd <- data.frame(x = c(x1, x1, x2), xend = c(x2, x1, x2),
                       y = c(y, y - tip * yr, y - tip * yr), yend = c(y, y, y))
      ld <- data.frame(x = (x1 + x2) / 2, y = y, label = s, stringsAsFactors = FALSE)
      if (!is.null(facet)) { sd[[facet]] <- nm; ld[[facet]] <- nm }
      seg[[length(seg) + 1]] <- sd
      lab[[length(lab) + 1]] <- ld
    }
  }
  if (length(seg) == 0) {
    return(if (is.null(ylim)) list() else list(ggplot2::coord_cartesian(ylim = ylim)))
  }
  seg <- do.call(rbind, seg); lab <- do.call(rbind, lab)
  lab_star <- lab[lab$label != "ns", , drop = FALSE]
  lab_ns   <- lab[lab$label == "ns", , drop = FALSE]
  layers <- list(
    ggplot2::geom_segment(data = seg, ggplot2::aes(x = x, xend = xend, y = y, yend = yend),
                          inherit.aes = FALSE, size = 0.3, colour = "black")
  )
  if (nrow(lab_star) > 0)
    layers <- c(layers, list(ggplot2::geom_text(data = lab_star, ggplot2::aes(x = x, y = y, label = label),
                                                inherit.aes = FALSE, vjust = 0.35, size = 4.5, colour = "black")))
  if (nrow(lab_ns) > 0)
    layers <- c(layers, list(ggplot2::geom_text(data = lab_ns, ggplot2::aes(x = x, y = y, label = label),
                                                inherit.aes = FALSE, vjust = -0.3, size = 3.4, fontface = "italic",
                                                colour = "black")))
  # invisible point above the highest bracket so that the star labels are never clipped at the top of the panel
  layers <- c(layers, list(ggplot2::geom_blank(data = data.frame(x = lv[1], y = max(seg$y) + 0.12 * yr),
                                               ggplot2::aes(x = x, y = y), inherit.aes = FALSE)))
  if (!is.null(ylim)) {
    ymax_needed <- max(seg$y) + 0.07 * yr
    layers <- c(layers, list(ggplot2::coord_cartesian(ylim = c(ylim[1], max(ylim[2], ymax_needed)))))
  }
  layers
}
