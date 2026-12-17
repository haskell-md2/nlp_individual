docker build -t css2gpl .
docker run --rm -v "$PWD/data:/data" css2gpl \
  /data/colors.css /data/palette.gpl "My CSS Palette" 4