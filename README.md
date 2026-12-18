# LCTech services

Interactive one-page brochure for video editing, AI video generation, performance marketing, and website and app development.

## View it

Open `index.html`, or serve the folder:

```bash
python3 -m http.server 8000
```

It is a static page with no build step, so any static host works.

## What is inside

- `index.html`: the whole page (HTML, CSS and JavaScript)
- `media/`: showreel, animated film, service animations and work samples
- `Our_Services.pdf`: one-page A4 version, made from `pdf.html`
- `film/`: source for the animated film, its music, the showreel and the PDF export

Contact details appear in the header and under the brief in `index.html`, in `EMAIL` in its script, and in `pdf.html`.

## Rebuild the media

Needs Node with Playwright, Google Chrome, ffmpeg, and Python with NumPy.

```bash
python3 film/music.py                      # writes bed.wav to the current folder
node film/render.cjs film film-silent.mp4  # animated film without sound
node film/render.cjs loops media           # four service animations
node film/pdf.cjs                          # Our_Services.pdf
```

`film/showreel.sh` cuts clips from the original client videos, which are not in this repository.
