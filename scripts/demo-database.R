# Rebuild frequency tables in a temporary SQLite database. No real IDs or dates.
# The surgery-to-stay links and staff assignments are deliberately fictional.
demo_db <- tempfile(fileext=".db")
stopifnot(nzchar(Sys.which("sqlite3")))
run_sql <- function(query) {
  sql <- tempfile()
  on.exit(unlink(sql))
  writeLines(query,sql)
  value <- system2("sqlite3", c("-bail","-csv","-header",shQuote(demo_db)),
                   stdin=sql, stdout=TRUE)
  if(!is.null(attr(value,"status"))) stop("SQLite failed")
  value
}
invisible(run_sql(c(".mode csv",
  "CREATE TABLE lengths(days INT, records INT);",
  ".import --skip 1 data/stays.csv lengths",
  "CREATE TABLE procedures(category TEXT, records INT);",
  ".import --skip 1 data/surgeries.csv procedures",
  "CREATE TABLE nurse(nurse_Id INTEGER PRIMARY KEY);",
  "WITH RECURSIVE seq(n) AS (VALUES(1) UNION ALL SELECT n+1 FROM seq WHERE n<15)
   INSERT INTO nurse SELECT n FROM seq;",
  "CREATE TABLE bedrecords AS WITH RECURSIVE seq(n) AS
    (VALUES(1) UNION ALL SELECT n+1 FROM seq WHERE n<1000)
   SELECT row_number() OVER (ORDER BY days,n) AS admission_Id,
          row_number() OVER (ORDER BY days,n) AS patient_Id,
          1+(n%15) AS nurse_Id, '2000-01-01' AS admission_Date,
          date('2000-01-01','+'||days||' days') AS discharge_Date
   FROM lengths JOIN seq ON n<=records;",
  "CREATE TABLE surgeryrecord AS WITH RECURSIVE seq(n) AS
    (VALUES(1) UNION ALL SELECT n+1 FROM seq WHERE n<1000)
   SELECT row_number() OVER (ORDER BY category,n) AS surgery_Id,
          1+((row_number() OVER (ORDER BY category,n)*137)%1000) AS patient_Id,
          1+(n%15) AS nurse_Id,category AS surgery_Type
   FROM procedures JOIN seq ON n<=records;")))
fetch_rows <- function(query) {
  for (p in c("","b.")) {
    original <- paste0("TIMESTAMPDIFF(DAY, ",p,"admission_Date, ",p,"discharge_Date)")
    replacement <- paste0("(julianday(",p,"discharge_Date)-julianday(",p,"admission_Date))")
    query <- gsub(original,replacement,query,fixed=TRUE)
  }
  read.csv(text=run_sql(query))
}
