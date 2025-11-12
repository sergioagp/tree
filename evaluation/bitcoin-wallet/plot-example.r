library(ggplot2)
library(ggplot2)

# Read data from a file
df <- read.csv("data.csv")


# subset the data to only include the OP-TEE subgroup
base_data <- subset(df, Subgroup == "OP-TEE")

# create an empty dataframe to store the results
result <- data.frame(Group = character(), Subgroup = character(), RelativeValue = numeric())

# loop through each group and calculate the relative value based on the OP-TEE subgroup
for (group in unique(df$Group)) {
  # get the value for the OP-TEE subgroup
  base_value <- base_data$Value[base_data$Group == group]
  
  # calculate the relative value for each subgroup in the group
  for (subgroup in unique(df$Subgroup[df$Group == group])) {
    value <- df$Value[df$Group == group & df$Subgroup == subgroup]
    relative_value <- base_value/value*100
    result <- rbind(result, data.frame(Group = group, Subgroup = subgroup, RelativeValue = relative_value))
  }
}
# print the results
print(result)

format_value <- function(Value) {
  if (Value < 1) {
    # Format in scientific notation with 3 significant digits
    formatted_value <- toupper(format(Value, scientific = TRUE, digits = 3))
  } else {
    # Round to 1 decimal place
    formatted_value <- round(Value, 1)
  }
  
  # Optionally add the unit "ms"
  formatted_value_with_unit <- paste(formatted_value, "ms")
  
  return(formatted_value_with_unit)
}



# Define colors for the bars
colors <- c("#b7b597", "#6b8a7a","#5e7d99", "#FF6F00", "#002B2F", "#A34200")

custom_labels <- function(x) {
  lookup_table <- c("1" = "1x", "2" = "10x", "3" = "10²x", "4" = "10³x", "5" = "10⁴x", "6" = "100⁵x")
  labels <- ifelse(as.character(x) %in% names(lookup_table), lookup_table[as.character(x)], paste0(x, "x"))
  return(labels)
}

# Create plot
p <- ggplot(df, aes(x = Group, y = result$RelativeValue, fill = Subgroup)) +
  geom_bar(stat = "identity", position = position_dodge(width = 0.4), width = 0.3) +
geom_errorbar(aes(ymin = result$RelativeValue - result$RelativeValue * (StdDev/Value),
                    ymax = result$RelativeValue + result$RelativeValue * (StdDev/Value)),
                width = 0.2, position = position_dodge(width = 0.4)) + # Add error bars
  geom_text(aes(label = paste0(sapply(Value/1000, format_value), "±", "", round(StdDev/Value*100, 2), "%")),
            position = position_dodge(width = 0.4), vjust = 0.5, angle = 90, hjust = -0.10, size = 5) +
  scale_fill_manual(values = colors, name = "Subgroup", labels = c("TA (OP-TEE)", "sTA (TREE)", "hybridTA (TREE)")) +
  # change x axis label
  # change x axis label
 scale_x_discrete(labels = c("check if\nmaster key", "create\nmaster key", "mnemonic to\nmaster key", "delete\nmaster key", "sign\ntransaction", "get\naddress")) +
 labs(title = NULL,
       x = NULL, y = NULL, fill = NULL) +
 scale_y_log10(breaks = c(1,10, 100, 1000, 10000,100000,1000000,10000000), limits = c(1,10000000), expand = c(0, 0), labels = c("0x", "0.1X", "1x", "10x", "10²x", "10³x","10⁴x", "100⁵x")) +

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
        text = element_text(size = 20)) # Change font size to 14

# Save plot as SVG file with 7x7 dimensions
ggsave("bitw_plot.png", plot = p, device = "png", width = 12, height = 9, units = "in")
ggsave("bitw_plot.pdf", plot = p, device = "pdf", width = 10, height = 8, units = "in")