library(DBI)
library(RMariaDB)
library(dplyr)
library(knitr)
library(ggplot2)


#_______________________________________________________________________________

#Connect to the database 

# Supply the connection locally. Do not commit connection settings.
config <- Sys.getenv(c("HOSPITAL_HOST","HOSPITAL_USER","HOSPITAL_PASSWORD","HOSPITAL_DATABASE"))
if(!all(nzchar(config))) stop("Missing local connection settings. See README.")
con <- DBI::dbConnect(RMariaDB::MariaDB(),host=config[[1]],user=config[[2]],
                      password=config[[3]],dbname=config[[4]])
rm(config)

#_______________________________________________________________________________

#Top Surgeries 

top_surgeries <- dbGetQuery(con, "
  SELECT surgery_Type,
         COUNT(*) AS total_surgeries
  FROM surgeryrecord
  GROUP BY surgery_Type
  ORDER BY total_surgeries DESC
  LIMIT 10;
")

knitr::kable(top_surgeries, caption = "Top 10 Most Common Surgeries")

ggplot(top_surgeries, aes(x = reorder(surgery_Type, total_surgeries), y = total_surgeries)) +
  geom_col(fill = "steelblue", color = "black") +
  geom_text(aes(label = total_surgeries), hjust = -0.1) +
  coord_flip() +
  labs(
    title = "Top 10 Most Common Surgeries",
    x = "",
    y = "Total Surgeries"
  )

#_______________________________________________________________________________

#Average Stay in Hospital 


avg_stay <- dbGetQuery(con, "
  SELECT ROUND(AVG(TIMESTAMPDIFF(DAY, admission_Date, discharge_Date)), 2) AS avg_stay_days
  FROM bedrecords
  WHERE admission_Date IS NOT NULL
    AND discharge_Date IS NOT NULL;
")

avg_stay

#The Distribution of Stay-Length

stay_distribution <- dbGetQuery(con, "
  SELECT TIMESTAMPDIFF(DAY, admission_Date, discharge_Date) AS stay_days,
         COUNT(*) AS num_records
  FROM bedrecords
  WHERE admission_Date IS NOT NULL
    AND discharge_Date IS NOT NULL
  GROUP BY stay_days
  ORDER BY stay_days;
")

stay_distribution


knitr::kable(avg_stay, caption = "Average Hospital Stay in Days")

knitr::kable(stay_distribution, caption = "Distribution of Hospital Stay Lengths")

ggplot(stay_distribution, aes(x = stay_days, y = num_records)) +
  geom_col(fill = "purple", color = "black") +
  geom_text(aes(label = num_records), vjust = -0.3, size = 3) +
  labs(
    title = "Distribution of Hospital Stay Lengths",
    x = "Length of Stay (Days)",
    y = "Number of bed records"
  )


#_______________________________________________________________________________


#Top Nurses: 


#Top Nurses Bed Assignments 


top_nurses_beds <- dbGetQuery(con, "
  SELECT n.nurse_Id,
         
         
         COUNT(b.admission_Id) AS total_bed_assignments
  FROM bedrecords b
  JOIN nurse n
    ON b.nurse_Id = n.nurse_Id
  GROUP BY n.nurse_Id
  ORDER BY total_bed_assignments DESC,  n.nurse_Id
  LIMIT 10;
")

knitr::kable(top_nurses_beds, caption = "Top 10 Nurses by Bed Assignments")

top_nurses_beds_plot <- top_nurses_beds |>
  mutate(nurse_label = paste("Staff",match(nurse_Id, unique(nurse_Id))))

ggplot(top_nurses_beds_plot,
       aes(x = reorder(nurse_label, total_bed_assignments), y = total_bed_assignments)) +
  geom_col(fill = "orange", color = "black") +
  geom_text(aes(label = total_bed_assignments), hjust = -0.1) +
  coord_flip() +
  labs(
    title = "Top 10 Nurses by Bed Assignments",
    x = "",
    y = "Total Bed Assignments"
  ) +
  expand_limits(y = max(top_nurses_beds_plot$total_bed_assignments) * 1.1)

#Top Nurses by Surgeries

top_nurses_surgeries <- dbGetQuery(con, "
  SELECT n.nurse_Id,
         
         
         COUNT(s.surgery_Id) AS total_surgeries_assisted
  FROM surgeryrecord s
  JOIN nurse n
    ON s.nurse_Id = n.nurse_Id
  GROUP BY n.nurse_Id
  ORDER BY total_surgeries_assisted DESC,  n.nurse_Id
  LIMIT 10;
")

knitr::kable(top_nurses_surgeries, caption = "Top 10 Nurses by Surgeries Assisted")

top_nurses_surgeries_plot <- top_nurses_surgeries |>
  mutate(nurse_label = paste("Staff",match(nurse_Id, unique(nurse_Id))))

ggplot(top_nurses_surgeries_plot,
       aes(x = reorder(nurse_label, total_surgeries_assisted), y = total_surgeries_assisted)) +
  geom_col(fill = "royalblue", color = "black") +
  geom_text(aes(label = total_surgeries_assisted), hjust = -0.1) +
  coord_flip() +
  labs(
    title = "Top 10 Nurses by Surgeries Assisted",
    x = " ",
    y = "Total Surgeries Assisted"
  ) +
  expand_limits(y = max(top_nurses_surgeries_plot$total_surgeries_assisted) * 1.1)

#----------------------------------------------------------------------------------------------


#Disconnect 

dbDisconnect(con)





