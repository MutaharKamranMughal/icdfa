cd /home/claude/lab9/screens
declare -A F=([s01_jpeg_display]="J_ub_law.jpg" [s02_reconstructed_display]="J_ub_law_reverse_dump.jpg" [s03_cat_dd_display]="cat_again.jpg" [s04_carved_00000004]="output/jpg-0-0/00000004.jpg" [s05_carved_00000008]="output/jpg-1-0/00000008.jpg" [s06_carved_00000005]="output/jpg-0-0/00000005.jpg" [s07_carved_00000016]="output/jpg-1-0/00000016.jpg")
for k in "${!F[@]}"; do t=$(TZ=Asia/Karachi date -r $k.png "+%Y-%m-%d %H:%M:%S PKT")
convert $k.png -background '#111827' -fill '#FDE047' -font DejaVu-Sans-Mono -pointsize 13 label:" \$ display ${F[$k]}" +swap -append -fill '#9CA3AF' -pointsize 11 label:" ImageMagick 6.9.12 display · lab VM ~/carvingLab · $t" -append +repage -depth 8 ../figs/$k.png; done
