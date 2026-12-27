# Independent check of the SQL using the aggregate tables.
stays <- read.csv("data/stays.csv")
ops <- read.csv("data/surgeries.csv")
stopifnot(identical(stays$days,1:45),all(stays$records>=0),
          nrow(ops)==10, !anyDuplicated(ops$category),max(ops$records)==39)
durations <- rep(stays$days,stays$records)
stopifnot(length(durations)==1000,sum(durations)==5128,median(durations)==3,
          round(mean(durations),2)==5.13)
group <- cut(stays$days,c(0,5,10,45),labels=c("1–5","6–10","11–45"))
totals <- aggregate(cbind(records,recorded_days=records*days)~group,stays,sum)
totals$record_pct <- 100*prop.table(totals$records)
totals$day_pct <- 100*prop.table(totals$recorded_days)
stopifnot(all(totals$records==c(776,147,77)),all(totals$recorded_days==c(2283,1200,1645)))
print(totals)
draw <- function() {
  ink <- "#182D45"
  cols <- c("#00746F","#C04A18")
  par(mar=rep(0,4),xaxs="i",yaxs="i",family="sans")
  plot.new()
  plot.window(xlim=c(0,160),ylim=c(0,90))
  label <- function(x,y,s,size=1,col=ink,font=1,adj=0)
    text(x,y,s,cex=size,col=col,font=font,adj=c(adj,.5))
  label(5,84,"HOSPITAL OPERATIONS     /     1,000 BED RECORDS",.9,cols[1],2)
  label(5,76,"Stays over 10 days accounted for nearly a third of all days",1.44,ink,2)
  label(5,69,"The median stay was 3 days. Longer stays pulled the mean up to 5.13 days.",1.04)
  rect(c(32,85),59,c(34,87),61,col=cols,border=NA)
  label(36,60,"Share of bed records",.97)
  label(89,60,"Share of recorded days",.97)
  for(i in 1:3) {
    y <- 49-(i-1)*17
    label(5,y,paste(totals$group[i],"days"),1.02,ink,2)
    values <- c(totals$record_pct[i],totals$day_pct[i])
    yy <- y+c(2.7,-2.7)
    rect(32,yy-2,32+1.4*values,yy+2,col=cols,border=NA)
    label(34+1.4*values,yy,sprintf("%.1f%%",values),.94,ink,2)
  }
  label(5,4,"Source: aggregate counts from the original SQL report   /   5,128 recorded days",.86)
}
if (requireNamespace("ragg",quietly=TRUE)) {
  ragg::agg_png("figures/stays.png",2000,1080,res=160)
} else {
  png("figures/stays.png",width=2000,height=1080,res=160)
}
draw()
invisible(dev.off())
