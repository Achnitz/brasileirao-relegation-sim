# Charts for the newsletter thread (labels in Portuguese, as published).
# Needs output/result.rds from R/model.R. Run from the repository root: Rscript R/charts.R

library(ggplot2)
r <- readRDS("output/result.rds"); f <- r$funil
f$passo <- c("Corinthians perde do Remo", "+ Botafogo vence o Santos", "+ Inter vence o Cruzeiro",
             "+ Inter tira os 7 gols de saldo\n(somando a goleada dele à do Remo)", "+ Mirassol não perde ou Grêmio\ngoleia (= Corinthians na Série B)")
f$um_em <- 1 / f$p
fmt <- function(x) ifelse(x < 1000, paste0("1 em ", round(x)), paste0("1 em ", format(round(x/1000), big.mark=".", decimal.mark=","), " mil"))
f$lab <- paste0(fmt(f$um_em), "  (", ifelse(f$p >= 0.01, paste0(format(round(100*f$p,1), decimal.mark=",", trim=TRUE), "%"),
                                         paste0(format(round(100*f$p,3), decimal.mark=",", trim=TRUE), "%")), ")")
f$passo <- factor(f$passo, levels = rev(f$passo))
f$final <- seq_len(nrow(f)) == nrow(f)
p <- ggplot(f, aes(x = um_em, y = passo)) +
  geom_col(aes(fill = final), width = 0.62) +
  geom_text(aes(label = lab), hjust = -0.08, size = 4.1, colour = "#1f2328", family = "Inter") +
  scale_x_log10(limits = c(1, 1.2e6), breaks = c(1, 10, 100, 1000, 1e4, 1e5),
                labels = c("1", "10", "100", "1 mil", "10 mil", "100 mil"), expand = c(0, 0)) +
  scale_fill_manual(values = c(`FALSE` = "#9aa4b1", `TRUE` = "#c8102e"), guide = "none") +
  labs(title = "O funil do rebaixamento corintiano",
       subtitle = "Cada linha soma uma condição à anterior. Chance de tudo acontecer junto, em 2 milhões de simulações.",
       x = "Acontece 1 vez em quantas últimas rodadas (escala log)", y = NULL,
       caption = "Modelo Poisson (mando, ataque, defesa) ajustado aos 370 jogos da Série A 2026. Dados: football-data.co.uk.\nDesempate: pontos, vitórias, saldo, gols pró. Felipe Achnitz") +
  theme_minimal(base_family = "Inter", base_size = 13) +
  theme(plot.title.position = "plot", plot.caption.position = "plot", plot.title = element_text(face = "bold", size = 18), plot.subtitle = element_text(colour = "#57606a", size = 11),
        plot.caption = element_text(colour = "#6e7781", size = 8.5, hjust = 0),
        panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
        panel.grid.major.x = element_line(colour = "#e6e8eb", linewidth = 0.4),
        axis.title.x = element_text(colour = "#57606a", size = 10, margin = margin(t = 8)), axis.text.y = element_text(colour = "#1f2328", size = 11.5),
        plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(16, 20, 12, 12))
ggsave("output/funnel.png", p, width = 10, height = 5.6, dpi = 200)

# ---------------------------------------------------------------
r <- readRDS("output/result.rds"); j <- r$jogos
tema <- theme_minimal(base_family = "Inter", base_size = 13) +
  theme(plot.title.position = "plot", plot.caption.position = "plot",
        plot.title = element_text(face = "bold", size = 18), plot.subtitle = element_text(colour = "#57606a", size = 11),
        plot.caption = element_text(colour = "#6e7781", size = 8.5, hjust = 0),
        panel.grid.minor = element_blank(), axis.text = element_text(colour = "#1f2328"),
        plot.background = element_rect(fill = "white", colour = NA), plot.margin = margin(16, 20, 12, 12))
cap <- "Modelo Poisson (mando, ataque, defesa), 370 jogos da Série A 2026, 2 milhões de simulações. Dados: football-data.co.uk. UFMG via CNN Brasil. Felipe Achnitz"

# --- Gráfico A: risco de queda por time, modelo x UFMG
times <- c("Internacional","Gremio","Botafogo RJ","Mirassol","Corinthians")
nomes <- c("Internacional","Grêmio","Botafogo","Mirassol","Corinthians")
risco <- data.frame(time = rep(nomes, 2), fonte = rep(c("Meu modelo","UFMG"), each = 5),
                    p = c(100*r$rebaix[times], 88.8, 66.4, 35.2, 9.5, 0.028))
risco$time <- factor(risco$time, levels = rev(nomes))
lab <- function(x) ifelse(x < 1, paste0(format(round(x, 3), decimal.mark = ",", trim = TRUE), "%"),
                          paste0(format(round(x), trim = TRUE), "%"))
seg <- reshape(risco, idvar = "time", timevar = "fonte", direction = "wide")
a <- ggplot(risco, aes(p, time)) +
  geom_segment(data = seg, aes(x = `p.Meu modelo`, xend = p.UFMG, y = time, yend = time), colour = "#d0d7de", linewidth = 1.2, inherit.aes = FALSE) +
  geom_point(aes(colour = fonte), size = 4.5, stroke = 0) +
  geom_text(data = subset(risco, fonte == "UFMG"), aes(label = lab(p)), nudge_y = 0.3, size = 3.6, colour = "#57606a", family = "Inter") +
  geom_text(data = subset(risco, fonte == "Meu modelo"), aes(label = lab(p)), nudge_y = -0.3, size = 3.6, colour = "#1f2328", family = "Inter") +
  scale_colour_manual(values = c("Meu modelo" = "#c8102e", "UFMG" = "#2f6fb3"), name = NULL) +
  scale_x_continuous(limits = c(0, 100), breaks = seq(0, 100, 25), labels = function(x) paste0(x, "%")) +
  labs(title = "Quem cai hoje à noite?", subtitle = "Chance de rebaixamento antes da última rodada. Remo e Chapecoense já caíram; sobram duas vagas para cinco times.",
       x = NULL, y = NULL, caption = cap) +
  tema + theme(legend.position = "top", legend.justification = "left", panel.grid.major.y = element_blank())
ggsave("output/risk-by-team.png", a, width = 10, height = 5.6, dpi = 200)

# --- Gráfico B: mapa Remo x Inter (dado que Botafogo vence e Mirassol não perde)
pk <- function(lh, la, k) sum(dpois(0:20 + k, lh) * dpois(0:20, la))   # P(mandante vence por k)
K <- 1:6
grid <- expand.grid(remo = K, inter = K)
grid$p <- mapply(function(k, m) pk(j$lam_casa[1], j$lam_fora[1], k) * pk(j$lam_fora[3], j$lam_casa[3], m), grid$remo, grid$inter)
grid$situacao <- ifelse(grid$remo + grid$inter > 7, "Inter passa: Corinthians cai*",
                  ifelse(grid$remo + grid$inter == 7, "Empata no saldo: decide o gol pró", "Corinthians fica"))
um_em <- function(p) { n <- 1/p; ifelse(n < 1000, paste0("1 em\n", round(n)),
                  ifelse(n < 1e6, paste0("1 em\n", format(round(n/1000), trim=TRUE), " mil"), paste0("1 em\n", format(round(n/1e6), big.mark=".", decimal.mark=",", trim=TRUE), " mi"))) }
grid$lab <- um_em(grid$p)
b <- ggplot(grid, aes(remo, inter)) +
  geom_tile(aes(fill = situacao), colour = "white", linewidth = 1.5) +
  geom_text(aes(label = lab), size = 3.6, lineheight = 0.85, family = "Inter",
            colour = ifelse(grid$situacao == "Corinthians fica", "#57606a", "white")) +
  scale_fill_manual(values = c("Corinthians fica" = "#eef1f4", "Empata no saldo: decide o gol pró" = "#e4848f",
                               "Inter passa: Corinthians cai*" = "#c8102e"), name = NULL) +
  scale_x_continuous(breaks = K, labels = paste0("Remo\npor ", K), expand = c(0, 0)) +
  scale_y_continuous(breaks = K, labels = paste0("Inter vence\npor ", K), expand = c(0, 0)) +
  coord_equal() +
  labs(title = "Onde mora o rebaixamento corintiano",
       subtitle = "O Inter tem 7 gols de saldo para tirar. Cada casa traz a chance daquele par de placares.",
       x = "Diferença na derrota do Corinthians em Belém", y = NULL,
       caption = "*Se o Botafogo também vencer e o Mirassol não perder.\nModelo Poisson ajustado aos 370 jogos da Série A 2026. Dados: football-data.co.uk. Felipe Achnitz") +
  tema + theme(legend.position = "top", legend.justification = "left", panel.grid = element_blank(),
               axis.text.x = element_text(size = 9.5), axis.text.y = element_text(size = 9.5, lineheight = 0.85),
               axis.title.x = element_text(colour = "#57606a", size = 10, margin = margin(t = 8)))
ggsave("output/remo-inter-map.png", b, width = 9, height = 9, dpi = 200)
