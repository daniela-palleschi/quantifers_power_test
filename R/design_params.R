# design parameters
n_languages  <- 8      # vary in simulation loop: 4, 5, 6, 7, 8
n_per_group  <- 30     # participants per language per age group
n_items      <- 8      # trials per quantifier x correct_response condition
quantifiers  <- c("None", "Some", "All")
age_groups   <- c("Adult", "Child")
correct_resp <- c("TRUE", "FALSE")

# fixed object-to-condition mapping from your actual stimuli
df_object_condition <- tribble(
  ~object,     ~quantifier, ~correct_response,
  # ALL, FALSE
  "bag",       "All",  "FALSE",
  "book",      "All",  "FALSE",
  "cup",       "All",  "FALSE",
  "fruit",     "All",  "FALSE",
  "hat",       "All",  "FALSE",
  "slipper",   "All",  "FALSE",
  "sock",      "All",  "FALSE",
  "spoon",     "All",  "FALSE",
  # NONE, FALSE
  "balloon",   "None", "FALSE",
  "fish",      "None", "FALSE",
  "leaf",      "None", "FALSE",
  "pencil",    "None", "FALSE",
  "shirt",     "None", "FALSE",
  "shoe",      "None", "FALSE",
  "stone",     "None", "FALSE",
  "umbrella",  "None", "FALSE",
  # SOME, FALSE
  "ball",      "Some", "FALSE",
  "balloon",   "Some", "FALSE",
  "banana",    "Some", "FALSE",
  "book",      "Some", "FALSE",
  "car",       "Some", "FALSE",
  "cup",       "Some", "FALSE",
  "flower",    "Some", "FALSE",
  "pencil",    "Some", "FALSE",
  # ALL, TRUE
  "ball",      "All",  "TRUE",
  "balloon",   "All",  "TRUE",
  "banana",    "All",  "TRUE",
  "car",       "All",  "TRUE",
  "flower",    "All",  "TRUE",
  "pencil",    "All",  "TRUE",
  "shirt",     "All",  "TRUE",
  "shoe",      "All",  "TRUE",
  # NONE, TRUE
  "bag",       "None", "TRUE",
  "bottle",    "None", "TRUE",
  "egg",       "None", "TRUE",
  "fruit",     "None", "TRUE",
  "hat",       "None", "TRUE",
  "slipper",   "None", "TRUE",
  "sock",      "None", "TRUE",
  "spoon",     "None", "TRUE",
  # SOME, TRUE
  "bottle",    "Some", "TRUE",
  "egg",       "Some", "TRUE",
  "fish",      "Some", "TRUE",
  "leaf",      "Some", "TRUE",
  "shirt",     "Some", "TRUE",
  "shoe",      "Some", "TRUE",
  "stone",     "Some", "TRUE",
  "umbrella",  "Some", "TRUE"
)