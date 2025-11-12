library(reshape2)
library(ggplot2)

# Total resources
total_LUT <- 70336
total_LUTRAM <- 28720
total_FF <- 141120
total_BRAM <- 216
total_DSP <- 360

# Create data frame with the number of resources used
data <- data.frame(
  Configuration = 1:4,
  LUT = c(6, 7.1, 8.2, 9.1),
  LUTRAM = c(1.3, 1.4, 1.4, 1.5),
  FF = c(3.7, 4.4, 5, 5.8),
  BRAM = c(1.8, 3.6, 5.5, 7.2),
  DSP = c(0, 0, 0, 0)
)

# Create data frame with the number of resources used
data_nmr <- data.frame(
  Configuration = 1:4,
  LUT = c(6, 7.1, 8.2, 9.1) * total_LUT / 100,
  LUTRAM = c(1.3, 1.4, 1.4, 1.5) * total_LUTRAM / 100,
  FF = c(3.7, 4.4, 5, 5.8) * total_FF / 100,
  BRAM = c(1.8, 3.6, 5.5, 7.2) * total_BRAM / 100,
  DSP = c(0, 0, 0, 0) * total_DSP / 100
)

# Melt the data frame to long format
data_long <- melt(data, id.vars = "Configuration", 
                  variable.name = "Resource", value.name = "Percentage")

# Melt the data_nmr to long format
data_nmr_long <- melt(data_nmr, id.vars = "Configuration", 
                      variable.name = "Resource", value.name = "ResourcesUsed")

# Merge the two long format data frames
data_merged <- merge(data_long, data_nmr_long, by = c("Configuration", "Resource"))

# Define the color palette
custom_colors <- c(
  "LUT" = "#4F727C",
  "LUTRAM" = "#D8CCB2",
  "FF" = "#769B81",
  "BRAM" = "#ACA499",
  "DSP" = "#4F727C"  # Reuse LUT color if desired
)

# Create the bar plot with updated labels showing "ResourcesUsed/total (percentage%)"
plot <- ggplot(data_merged, aes(x = factor(Configuration), y = Percentage, fill = Resource)) +
  geom_bar(stat = "identity", position = "dodge") +  # Create bar plot with dodged bars
  geom_text(aes(label = paste0(round(ResourcesUsed, 0),
                               " (", round(Percentage, 1), "%)")),
            position = position_dodge(width = 0.92), vjust = 0.7, angle = 90, hjust = -0.1, size = 5) +  # Add updated text labels
  labs(x = "Configuration", y = "Percentage (%)") +
  theme_minimal(base_size = 20) +                          # Use a clean theme
  scale_x_discrete(labels = c("1 tile", "2 tiles", "3 tiles", "4 tiles")) +
  scale_y_continuous(limits = c(0, 12), expand = c(0, 0.05)) + 
  scale_fill_manual(values = custom_colors)  + # Apply custom colors

  theme_bw() +
  # Add black lines for the x and y axes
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
# Save the updated plot as a PDF
ggsave("resource_utilization_bar.pdf", plot = plot, device = "pdf", width = 10, height = 8, units = "in")

# Print the plot to display it
print(plot)