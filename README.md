TikTok Analysis
================
Liam van der Bijl
2026-12-08

## Hypothesis Statement and Description of data

This repository contains a comparative analysis of two TikTok musicians: an emerging artist with a modest following and an established artist with a large audience. The objective of this study is to determine whether pre-release metrics can reliably predict TikTok video performance.

My name is Liam van der Bijl, and I am a music producer and musician.
Since 2021, I have been uploading videos onto TikTok as a musician. In
preparation for this project, I downloaded all the data from all my
videos off of TikTok, and prepped the data set by dummy encoding and
cleaning. I want to use data analysis and forecasting methods to predict
what makes a video’s views increase.

Here are some common points given to creators on how to get more
interactions on TikTok, which will be some things to test using my
stats:

- Time posted
- Description length
- Using specific trending hashtags
- Posting slideshows
- Number of pictures in slideshow
- Length of video
- If any of these metrics predict a video’s views at all

Here are some summary statistics from key variables in the cleaned data
set:

    ##    play_count       share_count       digg_count      collect_count    
    ##  Min.   :   27.0   Min.   : 0.000   Min.   :   5.00   Min.   :  0.000  
    ##  1st Qu.:  292.0   1st Qu.: 0.000   1st Qu.:  12.00   1st Qu.:  1.000  
    ##  Median :  404.0   Median : 0.000   Median :  24.00   Median :  2.000  
    ##  Mean   :  821.7   Mean   : 1.189   Mean   :  77.69   Mean   :  6.951  
    ##  3rd Qu.:  822.0   3rd Qu.: 1.000   3rd Qu.:  49.00   3rd Qu.:  5.000  
    ##  Max.   :12300.0   Max.   :71.000   Max.   :2924.00   Max.   :275.000  
    ##  comment_count     video_meta_duration
    ##  Min.   :  0.000   Min.   :  0.00     
    ##  1st Qu.:  0.000   1st Qu.: 15.00     
    ##  Median :  2.000   Median : 43.00     
    ##  Mean   :  4.322   Mean   : 51.09     
    ##  3rd Qu.:  4.000   3rd Qu.: 67.00     
    ##  Max.   :161.000   Max.   :191.00

Looking at the summary stats, we can see the spread of some of the
important predictors and metrics of the individual videos. Plays range
from 27 to 12,300, and likes (or diggs) ranges from 5 to 2,924. The most
interesting metric listed here is shares, which shows a very small mean
but high max, which means that most of the videos don’t get many shares,
but the occasional video gets a large amount of shares. Let’s start the
analysis by running a kitchen sink multiple regression model on all
numerical variables in the data set.

## Initial Regression & Multicollinearity Diagnostics

    ## 
    ## Call:
    ## lm(formula = play_count ~ . - text - date_posted, data = liam)
    ## 
    ## Residuals:
    ##     Min      1Q  Median      3Q     Max 
    ## -829.13 -256.54  -91.55  152.35 1391.40 
    ## 
    ## Coefficients: (1 not defined because of singularities)
    ##                                  Estimate Std. Error t value Pr(>|t|)    
    ## (Intercept)                      587.1420   209.0267   2.809  0.00580 ** 
    ## share_count                     -120.7529    24.1570  -4.999 1.97e-06 ***
    ## digg_count                         6.0929     0.2913  20.916  < 2e-16 ***
    ## collect_count                     23.0659     6.2262   3.705  0.00032 ***
    ## comment_count                     -9.1221    11.0911  -0.822  0.41243    
    ## video_meta_duration               -0.5804     1.0601  -0.547  0.58505    
    ## slideshow_image_count            -25.6526    28.2476  -0.908  0.36561    
    ## is_pinned_TRUE                 -1108.7212   449.4685  -2.467  0.01503 *  
    ## is_slideshow_TRUE                180.5616   174.8685   1.033  0.30387    
    ## music_meta_music_original_TRUE   -43.3705    98.0725  -0.442  0.65911    
    ## hashtag_count                      6.4939    26.1041   0.249  0.80396    
    ## hashtag_fyp_count                182.2964   167.7618   1.087  0.27936    
    ## hashtag_music_count               47.5041   115.5326   0.411  0.68167    
    ## hashtag_viral_count               13.7706   443.6939   0.031  0.97529    
    ## hashtag_newmusic_count           -58.2141   140.1114  -0.415  0.67852    
    ## mentions_count                    19.9787    93.5499   0.214  0.83125    
    ## title_char                        -1.8666     1.7356  -1.075  0.28429    
    ## time_posted_hours                 -3.9957     8.0456  -0.497  0.62035    
    ## effect_count                      -6.3159    73.8662  -0.086  0.93200    
    ## location_true                    -99.3230   111.0506  -0.894  0.37289    
    ## chicago_location_true             48.4598   176.2464   0.275  0.78382    
    ## album_name_true                        NA         NA      NA       NA    
    ## author_name_not_liam             158.7212   184.4333   0.861  0.39117    
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
    ## 
    ## Residual standard error: 422.9 on 121 degrees of freedom
    ## Multiple R-squared:  0.9306, Adjusted R-squared:  0.9185 
    ## F-statistic: 77.22 on 21 and 121 DF,  p-value: < 2.2e-16

Additionally, here is a correlation matrix between the variables:

![](README_files/figure-gfm/unnamed-chunk-3-1.png)<!-- -->

Looking at the outcome of this model and matrix, we can see that pinned
videos tend to have higher plays. This could either mean that pinned
videos get more views, or the user pins videos that have higher metrics.
Additionally, plays, shares, likes, comments, and saves are highly
correlated with each other. These metrics are also misleading, as they
occur after the video is played. That means these columns do not
describe the videos, and their correlations with views range from .85 -
.95, meaning that these variables are contributing strongly to the
multicolinearity of the model. Removing these and other problematic
dummy variables like album_name_true (perfect collinearity),
is_pinned_true (only describes 2 videos), and hashtag_viral_count (only
describes 1 video), here is the model generated:

## Refined Pre-Posting Model

    ## 
    ## Call:
    ## lm(formula = play_count ~ . - text - date_posted - comment_count - 
    ##     share_count - digg_count - collect_count - album_name_true - 
    ##     is_pinned_TRUE - hashtag_viral_count, data = liam)
    ## 
    ## Residuals:
    ##     Min      1Q  Median      3Q     Max 
    ## -1285.1  -600.8  -270.8    85.2 10774.4 
    ## 
    ## Coefficients:
    ##                                Estimate Std. Error t value Pr(>|t|)
    ## (Intercept)                     632.619    711.402   0.889    0.376
    ## video_meta_duration               1.571      3.728   0.421    0.674
    ## slideshow_image_count           -40.062    101.683  -0.394    0.694
    ## is_slideshow_TRUE               346.543    624.983   0.554    0.580
    ## music_meta_music_original_TRUE   47.659    345.684   0.138    0.891
    ## hashtag_count                    62.176     91.303   0.681    0.497
    ## hashtag_fyp_count              -707.784    585.899  -1.208    0.229
    ## hashtag_music_count             126.471    416.155   0.304    0.762
    ## hashtag_newmusic_count          328.016    496.664   0.660    0.510
    ## mentions_count                 -116.841    326.834  -0.357    0.721
    ## title_char                       -1.632      6.065  -0.269    0.788
    ## time_posted_hours               -15.297     27.217  -0.562    0.575
    ## effect_count                    133.673    263.598   0.507    0.613
    ## location_true                  -223.602    389.614  -0.574    0.567
    ## chicago_location_true          -402.579    629.809  -0.639    0.524
    ## author_name_not_liam            669.777    591.252   1.133    0.259
    ## 
    ## Residual standard error: 1527 on 127 degrees of freedom
    ## Multiple R-squared:  0.05011,    Adjusted R-squared:  -0.06208 
    ## F-statistic: 0.4466 on 15 and 127 DF,  p-value: 0.9615

This reveals a model with no statistically significant variables and a
very low R-squared of .05. This means that without the removed
variables, this model accounts for very little of the data set’s
variance.

## Benchmark Comparison: Noah Kahan

Because the outcome of the tests before led to an inconclusive result, I
wanted to compare my data with a TikTok artists who has actually done
well on the platform. Noah Kahan is a musical artist who has been active
since 2020, and has released 682 videos at the time of this analysis. He
has achieved a lot of success, acquiring almost 5 million followers and
over 140 million likes on the platform. Here is a comparable data set
after scraping and cleaning his profile:

    ##    play_count        share_count         digg_count      collect_count   
    ##  Min.   :   42900   Min.   :    14.0   Min.   :   1720   Min.   :    45  
    ##  1st Qu.:  278500   1st Qu.:   430.5   1st Qu.:  31450   1st Qu.:  1003  
    ##  Median :  761400   Median :  2045.0   Median : 105500   Median :  3406  
    ##  Mean   : 1777731   Mean   :  8397.4   Mean   : 203313   Mean   :  8977  
    ##  3rd Qu.: 1950000   3rd Qu.:  8182.0   3rd Qu.: 268350   3rd Qu.: 10495  
    ##  Max.   :66400000   Max.   :130900.0   Max.   :1700000   Max.   :110818  
    ##  comment_count   video_meta_duration
    ##  Min.   :   26   Min.   :  0.00     
    ##  1st Qu.:  301   1st Qu.: 15.00     
    ##  Median :  731   Median : 33.00     
    ##  Mean   : 1373   Mean   : 38.08     
    ##  3rd Qu.: 1619   3rd Qu.: 52.00     
    ##  Max.   :11100   Max.   :296.00

Let’s run a correlation matrix to visualize any differences between the
two data sets.

![](README_files/figure-gfm/unnamed-chunk-6-1.png)<!-- -->

This matrix looks very similar to the matrix run before. Let’s try
running some regressions to fully compare the outcomes of the two data
sets. Running the same pre-posting model on the Noah Kahan dataset
(excluding engagement metrics, `is_pinned_true`, and `album_name_true`)
yields the following results:

    ## 
    ## Call:
    ## lm(formula = play_count ~ . - text - date_posted - comment_count - 
    ##     share_count - digg_count - collect_count - album_name_true - 
    ##     is_pinned_true, data = noah)
    ## 
    ## Residuals:
    ##      Min       1Q   Median       3Q      Max 
    ## -6739891 -1147630  -518651   376935 58044179 
    ## 
    ## Coefficients:
    ##                                  Estimate Std. Error t value Pr(>|t|)    
    ## (Intercept)                      632291.7   722251.9   0.875  0.38165    
    ## video_meta_duration               -1718.6     4465.1  -0.385  0.70044    
    ## slideshow_image_count           -128607.3   333340.0  -0.386  0.69976    
    ## is_slideshow_true                644474.0  1198746.1   0.538  0.59102    
    ## music_meta_music_original_true    13496.6   307649.7   0.044  0.96502    
    ## is_ad_true                      4792363.3   439982.0  10.892  < 2e-16 ***
    ## is_sponsored_true              -3338400.3  2504953.3  -1.333  0.18308    
    ## hashtag_count                   -181817.4    68574.3  -2.651  0.00821 ** 
    ## hashtag_music_count              778489.8  3570413.7   0.218  0.82747    
    ## hashtag_newmusic_count           613884.4   417069.9   1.472  0.14152    
    ## mentions_count                   625024.7   268992.9   2.324  0.02045 *  
    ## title_char                          431.7      981.8   0.440  0.66029    
    ## time_posted_hours                 83619.9    38604.4   2.166  0.03066 *  
    ## effect_count                    -375222.6   153152.3  -2.450  0.01454 *  
    ## location_true                  -1179144.7   866478.9  -1.361  0.17402    
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
    ## 
    ## Residual standard error: 3488000 on 668 degrees of freedom
    ## Multiple R-squared:  0.1732, Adjusted R-squared:  0.1558 
    ## F-statistic: 9.992 on 14 and 668 DF,  p-value: < 2.2e-16

Looking at this outcome, this reveals some changes needed to both
datasets.

- **Scale** - for comparison, both data sets need to show the same
  scale. This can be completed by setting both label variables,
  `play_count`, to l`og(play_count)`. This will reveal a percent change
  in `play_count`, rather than a specific views change, which is not on
  the same scale.

- **Time** - Neither data set accounts for time since start, which is
  especially important to account for in the Noah Kahan data set, as his
  audience grew greatly over time. Adding a `days_since_start` variable
  using the unused `date_posted` variables in both data sets should
  increase the R-squared and improve the models.

- **Further Data Selection** - Variables such as `is_sponsored_true` and
  `hashtag_music_count` should be excluded, as each accounts for only a
  few posts. Additionally, the noah data set shows a strong
  statistically significant relation between high views and
  advertisements. Removing these posts should show only organic posts.

<!-- -->

    ## 
    ## Call:
    ## lm(formula = log(play_count) ~ days_since_start + video_meta_duration + 
    ##     is_slideshow_TRUE + slideshow_image_count + music_meta_music_original_TRUE + 
    ##     hashtag_count + hashtag_newmusic_count + mentions_count + 
    ##     title_char + time_posted_hours + effect_count + location_true, 
    ##     data = liam)
    ## 
    ## Residuals:
    ##      Min       1Q   Median       3Q      Max 
    ## -2.54714 -0.58301 -0.08516  0.59448  3.15565 
    ## 
    ## Coefficients:
    ##                                  Estimate Std. Error t value Pr(>|t|)    
    ## (Intercept)                     5.8838025  0.4384320  13.420   <2e-16 ***
    ## days_since_start                0.0003533  0.0002134   1.656   0.1002    
    ## video_meta_duration            -0.0011872  0.0022748  -0.522   0.6026    
    ## is_slideshow_TRUE               0.5923553  0.3896410   1.520   0.1309    
    ## slideshow_image_count          -0.1119189  0.0624652  -1.792   0.0755 .  
    ## music_meta_music_original_TRUE -0.0725658  0.2169066  -0.335   0.7385    
    ## hashtag_count                   0.0329116  0.0505430   0.651   0.5161    
    ## hashtag_newmusic_count         -0.0138003  0.3008409  -0.046   0.9635    
    ## mentions_count                  0.0222934  0.1960363   0.114   0.9096    
    ## title_char                     -0.0014858  0.0037351  -0.398   0.6914    
    ## time_posted_hours               0.0020613  0.0170995   0.121   0.9042    
    ## effect_count                    0.1001552  0.1225162   0.817   0.4151    
    ## location_true                  -0.2313577  0.2173928  -1.064   0.2892    
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
    ## 
    ## Residual standard error: 0.9539 on 130 degrees of freedom
    ## Multiple R-squared:  0.1119, Adjusted R-squared:  0.02997 
    ## F-statistic: 1.366 on 12 and 130 DF,  p-value: 0.1905

    ## 
    ## Call:
    ## lm(formula = log(play_count) ~ days_since_start + video_meta_duration + 
    ##     slideshow_image_count + is_slideshow_true + music_meta_music_original_true + 
    ##     hashtag_count + hashtag_newmusic_count + mentions_count + 
    ##     title_char + time_posted_hours + effect_count + location_true, 
    ##     data = noah.org)
    ## 
    ## Residuals:
    ##     Min      1Q  Median      3Q     Max 
    ## -2.1192 -0.6806 -0.1513  0.6365  3.1602 
    ## 
    ## Coefficients:
    ##                                  Estimate Std. Error t value Pr(>|t|)    
    ## (Intercept)                     1.048e+01  2.316e-01  45.266  < 2e-16 ***
    ## days_since_start                1.617e-03  7.625e-05  21.209  < 2e-16 ***
    ## video_meta_duration            -4.750e-04  1.274e-03  -0.373   0.7094    
    ## slideshow_image_count          -3.473e-02  8.778e-02  -0.396   0.6925    
    ## is_slideshow_true               2.701e-01  3.184e-01   0.848   0.3967    
    ## music_meta_music_original_true  1.355e-01  8.690e-02   1.559   0.1195    
    ## hashtag_count                   1.233e-01  2.074e-02   5.945 4.71e-09 ***
    ## hashtag_newmusic_count          1.974e-01  1.188e-01   1.662   0.0971 .  
    ## mentions_count                  1.474e-01  7.445e-02   1.979   0.0483 *  
    ## title_char                     -1.774e-04  2.665e-04  -0.666   0.5059    
    ## time_posted_hours               1.862e-02  1.060e-02   1.756   0.0796 .  
    ## effect_count                    5.390e-02  4.644e-02   1.160   0.2463    
    ## location_true                  -3.355e-01  2.502e-01  -1.341   0.1805    
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
    ## 
    ## Residual standard error: 0.9156 on 595 degrees of freedom
    ## Multiple R-squared:  0.5039, Adjusted R-squared:  0.4939 
    ## F-statistic: 50.37 on 12 and 595 DF,  p-value: < 2.2e-16

## Standardized Comparison & Recommendations

Looking at the outcome of these tests, we can compare the signs for each
coefficient to decide whether they are related.

| Feature | Your Account (beta) | Your p | Noah Organic (beta) | Noah p | Same Direction? |
|:---|:--:|:--:|:--:|:--:|:--:|
| Days Since Start | +0.175 | 0.100 | +0.762 | \<0.001 | Yes |
| Hashtag Count | +0.130 | 0.516 | +0.240 | \<0.001 | Yes |
| Mentions Count | +0.010 | 0.910 | +0.060 | 0.048 | Yes |
| Time Posted (Hours) | +0.011 | 0.904 | +0.055 | 0.080 | Yes |
| Is Slideshow | +0.240 | 0.131 | +0.048 | 0.397 | Yes |
| Effect Count | +0.084 | 0.415 | +0.041 | 0.246 | Yes |
| Location Tagged | -0.101 | 0.289 | -0.039 | 0.180 | Yes |
| Slideshow Image Count | -0.254 | 0.076 | -0.022 | 0.693 | Yes |
| Caption Length | -0.073 | 0.691 | -0.021 | 0.506 | Yes |
| Video Duration | -0.056 | 0.603 | -0.012 | 0.709 | Yes |
| \#newmusic Used | -0.007 | 0.963 | +0.060 | 0.097 | No |
| Original Audio | -0.034 | 0.739 | +0.048 | 0.120 | No |

Standardized Pre-Posting Content Effects on log(play_count)

![](README_files/figure-gfm/standardized-coef-plot-1.png)<!-- -->

Looking at this comparison table that shows the direction of each
coefficient, we can see that most of the shared coefficient signs are
the same. This shows that even though the sample size of the liam data
set is much smaller than the noah.org data set (143 to 608) the
directions remain mostly the same (10 of 12). This is a good sign that
the liam data set mirrors the relation in views in the organic noah data
set. Both accounts show trends in time, with views growing since the
creation of both accounts. Here are some results interpreted by the two
models run:

- **Hashtags -** More hashtags written in the description of a video
  produce higher views, looking at the output of the noah model.

- **Slideshows -** Slideshows effect smaller artists more than bigger
  ones, looking at the comparison between the two models. Additionally,
  fewer images perform better.

- **Original Audio -** The last compared coefficient, `original_audio`,
  shows that as you grow bigger as an artist, original audio helps you
  grow more. Fans actively search for and recognize Noah’s songs; at a
  smaller scale, using existing/trending audio trends slightly better.

- **Non-significant -** Across both accounts, `video_meta_duration`,
  `title_char` (caption length), and `location_true` have tiny,
  non-significant negative effects.

The liam data set has an adj. R-squared of .030, and the noah data set
has an adj. R-squared of .49. Ultimately, that means these descriptors
describe a more popular artist better. These R-squared metrics are still
quite low for both artists, and show that unmeasured factors, such as
the TikTok algorithm and creative quality, account for most of the
model’s variance. These are things that are hard to measure, and are
left in the error value of these models.

## Conclusion

TikTok is a great place for new musicians and artists to get discovered.
Often these days, it is the only place for them to find their audience.
It is often said that growth is simple. All you have to do is be
consistent in your posting, but when that doesn’t work, new artists
often look to see what they could be doing better. By using this
analysis, I am able to say that there are some things that help, but it
is mostly noise. The best thing to do to grow your audience is to keep
posting. Time was the biggest influence in both data sets analyzed. At
the end of the day, it is very hard to measure how to make your videos
perform better, especially if you are a small artist.
