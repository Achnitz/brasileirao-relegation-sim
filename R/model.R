# How wrong does it have to go for Corinthians to be relegated?
# Simple Poisson model, Brazilian Série A 2026, run before the final round (2 Dec 2026).
# Data: football-data.co.uk (BRA.csv), the 370 Série A 2026 matches up to round 37.
# Run from the repository root: Rscript R/model.R
set.seed(2026)
d <- read.csv("data/br2026.csv", stringsAsFactors = FALSE)

# 1) Standings before the final round (matches the official CBF table)
tabela <- function(d) {
  long <- rbind(data.frame(t=d$home, gp=d$hg, gc=d$ag), data.frame(t=d$away, gp=d$ag, gc=d$hg))
  long$p <- ifelse(long$gp > long$gc, 3, ifelse(long$gp == long$gc, 1, 0))
  a <- aggregate(cbind(P=p, V=gp>gc, GP=gp, GC=gc) ~ t, long, sum)
  a$SG <- a$GP - a$GC
  a[order(-a$P, -a$V, -a$SG, -a$GP), ]
}
tab <- tabela(d); print(tab[12:20, ], row.names = FALSE)

# 2) Model: goals ~ home advantage + team attack + opponent defence (Poisson GLM)
long <- rbind(data.frame(gols=d$hg, time=d$home, adv=d$away, casa=1),
              data.frame(gols=d$ag, time=d$away, adv=d$home, casa=0))
fit <- glm(gols ~ casa + time + adv, family = poisson, data = long)
lam <- function(h, a) {
  nd <- data.frame(casa=c(1,0), time=c(h,a), adv=c(a,h))
  predict(fit, nd, type = "response")
}
jogos <- data.frame(home=c("Remo","Santos","Cruzeiro","Gremio"),
                    away=c("Corinthians","Botafogo RJ","Internacional","Mirassol"))
L <- t(mapply(lam, jogos$home, jogos$away))
jogos$lam_casa <- L[,1]; jogos$lam_fora <- L[,2]
jogos$p_casa <- jogos$p_emp <- jogos$p_fora <- NA
for (i in 1:4) { m <- outer(dpois(0:12, L[i,1]), dpois(0:12, L[i,2]))
  jogos$p_casa[i] <- sum(m[lower.tri(m)]); jogos$p_emp[i] <- sum(diag(m)); jogos$p_fora[i] <- sum(m[upper.tri(m)]) }
print(jogos, digits = 3)

# 3) Monte Carlo simulation of the final round
N <- 2e6
base <- tab[tab$t %in% c("Corinthians","Mirassol","Botafogo RJ","Internacional","Gremio"), ]
rownames(base) <- base$t
gh <- sapply(1:4, function(i) rpois(N, L[i,1])); ga <- sapply(1:4, function(i) rpois(N, L[i,2]))
upd <- function(team, gf, ga_) {
  b <- base[team, ]
  list(P = b$P + ifelse(gf>ga_,3,ifelse(gf==ga_,1,0)), V = b$V + (gf>ga_),
       SG = b$SG + gf - ga_, GP = b$GP + gf)
}
S <- list(
  Corinthians   = upd("Corinthians",  ga[,1], gh[,1]),
  `Botafogo RJ` = upd("Botafogo RJ",  ga[,2], gh[,2]),
  Internacional = upd("Internacional",ga[,3], gh[,3]),
  Gremio        = upd("Gremio",       gh[,4], ga[,4]),
  Mirassol      = upd("Mirassol",     ga[,4], gh[,4]))
# tie-breakers: points, wins, goal difference, goals scored (head-to-head and cards left out)
chave <- sapply(S, function(s) s$P*1e9 + s$V*1e7 + (s$SG+500)*1e3 + s$GP)
# relegated = one of the 2 worst among these 5 (Remo and Chapecoense were already down)
pos <- t(apply(-chave, 1, rank, ties.method = "max"))  # 5 = worst
rebaix <- colMeans(pos >= 4)
print(round(100*rebaix, 3))

cor_cai <- pos[, "Corinthians"] >= 4
cat("\nCorinthians relegated in", sum(cor_cai), "of", N, "simulations =", 100*mean(cor_cai), "%\n")

# 4) The steps of the funnel (each row adds one condition to the previous one)
perde <- gh[,1] > ga[,1]
bota  <- ga[,2] > gh[,2]
inter_passa <- chave[,"Internacional"] > chave[,"Corinthians"]
mir_passa   <- chave[,"Mirassol"] > chave[,"Corinthians"]
gre_passa   <- chave[,"Gremio"] > chave[,"Corinthians"]
funil <- data.frame(
  step = c("Corinthians lose to Remo", "...and Botafogo beat Santos",
            "...and Inter beat Cruzeiro", "...with combined margins above 7",
            "...and one more rival overtakes (Mirassol or Grêmio)"),
  p = c(mean(perde), mean(perde & bota),
        mean(perde & bota & gh[,3] < ga[,3]),
        mean(perde & bota & inter_passa),
        mean(cor_cai)))
print(funil)
write.csv(funil, "output/funnel.csv", row.names = FALSE)
saveRDS(list(jogos=jogos, rebaix=rebaix, funil=funil, N=N), "output/result.rds")

# 5) Most likely relegation scenarios (score combinations)
if (sum(cor_cai) > 0) {
  pl <- paste0("Remo ", gh[cor_cai,1], "x", ga[cor_cai,1], " Cor | San ", gh[cor_cai,2], "x", ga[cor_cai,2],
               " Bot | Cru ", gh[cor_cai,3], "x", ga[cor_cai,3], " Int | Gre ", gh[cor_cai,4], "x", ga[cor_cai,4], " Mir")
  print(head(sort(table(pl), decreasing = TRUE), 10))
}
