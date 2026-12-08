library(tidyverse)
library(janitor)
library(skimr)
library(fastDummies)

#----------------------------------------------------------------------------
# Run this r script first to read in the first data set and  create the 
# "tiktok_clean_dataset" csv file.
#----------------------------------------------------------------------------

# Read data and get summary statistics
data = read.csv("dataset_tiktok-scraper_2026-11-16_22-05-01-269.csv")
glimpse(data)
skim(data)

# Remove empty and unusefull columns
clean_data = data %>% 
  remove_empty(which = "cols") %>% 
  select(
    -createTime,
    -detailedMentions.0.id,
    -detailedMentions.0.nickName,
    -detailedMentions.0.profileUrl,
    -detailedMentions.1.id,
    -detailedMentions.1.profileUrl,
    -detailedMentions.1.nickName,
    -effectStickers.0.ID,
    -effectStickers.0.stickerStats.useCount,
    -effectStickers.1.ID,
    -effectStickers.1.stickerStats.useCount,
    -id,
    -musicMeta.originalCoverMediumUrl,
    -musicMeta.musicId,
    -musicMeta.coverMediumUrl,
    -musicMeta.playUrl,
    -repostCount,
    -videoMeta.coverUrl,
    -videoMeta.definition,
    -videoMeta.format,
    -videoMeta.height,
    -videoMeta.coverUrl,
    -videoMeta.subtitleLinks.0.downloadLink,
    -videoMeta.subtitleLinks.0.language,
    -videoMeta.subtitleLinks.0.source,
    -videoMeta.subtitleLinks.0.sourceUnabbreviated,
    -videoMeta.subtitleLinks.0.tiktokLink,
    -videoMeta.subtitleLinks.0.version,
    -videoMeta.subtitleLinks.1.downloadLink,
    -videoMeta.subtitleLinks.1.language,
    -videoMeta.subtitleLinks.1.source,
    -videoMeta.subtitleLinks.1.sourceUnabbreviated,
    -videoMeta.subtitleLinks.1.tiktokLink,
    -videoMeta.subtitleLinks.1.version,
    -videoMeta.width,
    -webVideoUrl,
    -videoMeta.originalCoverUrl,
    -ends_with("tiktokLink"),
    -textLanguage,
    -musicMeta.musicName
  ) %>% 
  clean_names()

# Number of images transformation
clean_data = clean_data  %>%
  rowwise() %>% 
  mutate(slideshow_image_count = 
      sum(c_across(starts_with("slideshow_image_links") & ends_with("download_link")) != "")
  ) %>%
  ungroup() %>% 
  select(-starts_with("slideshow_image_links_"))

# Time/Date separation & cleanup
clean_data = clean_data %>% 
  mutate(date_time_reformatted = ymd_hms(create_time_iso)) %>% 
  mutate(date_time_CST = with_tz(date_time_reformatted, tzone = "America/Chicago")) %>% 
  select(
    -create_time_iso,
    -date_time_reformatted
  ) %>% 
  separate_wider_delim(cols = date_time_CST, delim = " ", names = c("date_posted", "time_posted"))

# Reorder data
clean_data = clean_data %>% 
  relocate(play_count, 
           share_count, 
           digg_count)

# Dummies
clean_data = clean_data %>% 
  dummy_cols(select_columns = c("is_pinned", "is_slideshow","music_meta_music_original")) %>% 
  select(
    -is_pinned_FALSE,
    -is_slideshow_FALSE,
    -is_pinned,
    -is_slideshow,
    -music_meta_music_original,
    -music_meta_music_original_FALSE
  )

# Number of hash tags transformation
clean_data = clean_data  %>%
  rowwise() %>% 
  mutate(hashtag_count = 
           sum(c_across(starts_with("hashtags") & ends_with("name")) != "")
  ) %>%
  ungroup()

# Number of fyp hash transformation
clean_data = clean_data  %>%
  rowwise() %>% 
  mutate(hashtag_fyp_count = 
           sum(c_across(starts_with("hashtags") & ends_with("name")) == "fypppppppppppppppppppppp")
  ) %>%
  ungroup()

# Number of music hash transformation
clean_data = clean_data  %>%
  rowwise() %>% 
  mutate(hashtag_music_count = 
           sum(c_across(starts_with("hashtags") & ends_with("name")) == "music")
  ) %>%
  ungroup()

# Number of fypシ゚viral hash transformation
clean_data = clean_data  %>%
  rowwise() %>% 
  mutate(hashtag_viral_count = 
           sum(c_across(starts_with("hashtags") & ends_with("name")) == "fypシ゚viral")
  ) %>%
  ungroup()

# Number of newmusic hash transformation
clean_data = clean_data  %>%
  rowwise() %>% 
  mutate(hashtag_newmusic_count = 
           sum(c_across(starts_with("hashtags") & ends_with("name")) == "newmusic")
  ) %>%
  ungroup()

# Remove hastag columns
clean_data = clean_data %>% 
  select(-starts_with("hashtags"))

# Number of mentions transformation
clean_data = clean_data  %>%
  rowwise() %>% 
  mutate(mentions_count = 
           sum(c_across(starts_with("detailed") & ends_with("name")) != "")
  ) %>% ungroup() %>%
  select(
    -detailed_mentions_0_name,
    -detailed_mentions_1_name
  )

# Number of characters in description
clean_data = clean_data %>% mutate(title_char = nchar(text))

# Convert the time into a decimal
clean_data = clean_data %>% 
  mutate(time_posted_hours = as.numeric(hms(time_posted)) / 3600) %>% 
  select(-time_posted)

# Number of effects transformation
clean_data = clean_data  %>%
  rowwise() %>% 
  mutate(effect_count = 
           sum(c_across(starts_with("effect") & ends_with("name")) != "")
  ) %>% ungroup() %>%
  select(
    -effect_stickers_0_name,
    -effect_stickers_1_name
  )

# dummy for if there is a location
clean_data = clean_data  %>%
  rowwise() %>% 
  mutate(location_true = 
           sum(c_across(starts_with("location") & ends_with("address")) != "")
  ) %>% ungroup() %>%
  select(
    -location_meta_address
  )

# Number of Chicago transformation
clean_data = clean_data  %>%
  rowwise() %>% 
  mutate(chicago_location_true = 
           sum(c_across(starts_with("location") & ends_with("name")) == "Chicago")
  ) %>% ungroup() %>%
  select(
    -location_meta_location_name
  )

# Dummy if album
clean_data = clean_data  %>%
  rowwise() %>% 
  mutate(album_name_true = 
           sum(c_across(starts_with("music_meta") & ends_with("album")) != "")
  ) %>% ungroup() %>%
  select(
    -music_meta_music_album
  )

# Dummy if not author Liam
clean_data = clean_data  %>%
  rowwise() %>% 
  mutate(author_name_not_liam = 
           sum(c_across(starts_with("music_meta") & ends_with("author")) != "Liam van der Bijl")
  ) %>% ungroup() %>%
  select(
    -music_meta_music_author
  )

# Write new CSV file with clean data
write.csv(clean_data, "tiktok_clean_dataset.csv")
