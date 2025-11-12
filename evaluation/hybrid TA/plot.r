library(ggplot2)

# Read data from a file
df <- read.csv("data.csv")


# subset the data to only include the OP-TEE subgroup
base_data <- subset(df, Subgroup == "M1")

# create an empty dataframe to store the results
result <- data.frame(Group = character(), Subgroup = character(), RelativeValue = numeric())

# loop through each group and calculate the relative value based on the OP-TEE subgroup
for (group in unique(df$Group)) {
  # get the value for the OP-TEE subgroup
  base_value <- base_data$Value[base_data$Group == group]
  
  # calculate the relative value for each subgroup in the group
  for (subgroup in unique(df$Subgroup[df$Group == group])) {
    value <- df$Value[df$Group == group & df$Subgroup == subgroup]
    relative_value <- base_value/value
    result <- rbind(result, data.frame(Group = group, Subgroup = subgroup, RelativeValue = relative_value))
  }
}
# print the results
print(result)

# Define colors for the bars
colors <- c("#b7b597", "#6b8a7a","#5e7d99", "#7a6b8aff", "#002B2F", "#A34200")

# Create plot
p <- ggplot(df, aes(x = Group, y = result$RelativeValue, fill = Subgroup)) +
  geom_bar(stat = "identity", position = position_dodge(width = 0.4), width = 0.3) +
  geom_errorbar(aes(ymin = result$RelativeValue - result$RelativeValue * (StdDev/Value),
                    ymax = result$RelativeValue + result$RelativeValue * (StdDev/Value)),
                    width = 0.2, position = position_dodge(width = 0.4)) + # Add error bars
  geom_text(aes(label = paste0(round(Value, 2), " ms ", "±", " ", round(StdDev/Value*100, 2), "%")),
            position = position_dodge(width = 0.4), vjust = 0.5, angle = 90, hjust = -0.05, size = 7) +
  scale_fill_manual(values = colors, name = "Subgroup", labels = c("development-time model", "runtime model")) +
  
  # Customize x-axis labels with additional text
  scale_x_discrete(labels = c("16 kiB", "64 kiB", "256 kiB", "1 MiB")) +
  
  labs(title = NULL,
       x = "Software binary size", y = NULL, fill = NULL) +
  
  scale_y_continuous(breaks = seq(0, 1.6, .2), limits = c(0, 1.6), expand = c(0, 0), labels = function(x) paste0(x, "x")) +

  theme_bw() +
  theme(plot.title = element_text(hjust = 0.),
        legend.position = "top",
        legend.direction = "horizontal",
        legend.box = "horizontal",
        legend.justification = c("right", "top"),
        legend.box.just = "right",
        legend.title = element_blank(),
        panel.background = element_rect(fill = NA),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        axis.line = element_line(colour = "black"),
        panel.border = element_blank(),
        axis.text.x = element_text(angle = 0, hjust = 0.5, vjust = 0.9),
        text = element_text(size = 20)) # Change font size to 20

# Save plot as PNG and PDF
ggsave("g_plot.png", plot = p, device = "png", width = 16, height = 9, units = "in")
ggsave("hybridTAs.pdf", plot = p, device = "pdf", width = 10, height = 9, units = "in")




# Group,Subgroup, Subsubgroup,Value,StdDev
# 1_16KB,M1,hardware, 57.41,0.58936
# 1_16KB,M1,software, 0,0
# 1_16KB,M2,hardware, 57.41,0.58
# 1_16KB,M2,software,0.96, 0.4923
# 2_64KB,M1,hardware,57.41,0.59
# 2_64KB,M1,software,0,0
# 2_64KB,M2,hardware,57.41,0.6
# 2_64KB,M2,software,3.85, 0.52705
# 3_256KB,M1,hardware, 57.41,0.57
# 3_256KB,M1,software, 0,0
# 3_256KB,M2,hardware,57.41,0.58
# 3_256KB,M2,software,15.40,0.536
# 4_1MB,M1,hardware, 57.41,0.580
# 4_1MB,M1,software, 0,0
# 4_1MB,M2,hardware, 57.41,0.58
# 4_1MB,M2,software,60.1,0.5777