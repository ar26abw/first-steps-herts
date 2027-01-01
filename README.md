# First Steps Herts

A single-page website that helps new University of Hertfordshire students find affordable ways to get active, explore the area and meet people.

> **Status:** in development. Posts are now chosen and sorted into topics for a new student. Progress is tracked in [Issues](https://github.com/ar26abw/first-steps-herts/issues).

## How it works

1. The page loads a shared set of posts from five student WordPress projects into a SQLite database in the browser.
2. `curation.sql` decides which posts are shown and how they are organised.
3. `site.html` queries the database and displays the results.

## Run it locally

You need Python 3 and an internet connection, because the database loader and shared data are hosted online.

```
python -m http.server 8000
```

Then open <http://localhost:8000/site.html>. Opening the file directly won't work properly, because browsers can block it from loading `curation.sql`.

## Images

Images are not stored in this repository because of their size. To see them, copy the `images` folders from the supplied starter zip into `site1` to `site5`:

```
site1/images/
site2/images/
...
site5/images/
```

## Main files

| File | Purpose |
|---|---|
| `persona.md` | Who the site is for and what they need |
| `curation.sql` | Chooses and organises the content |
| `site.html` | The website |
| `site.css` | How the site looks |
| `site.js` | Runs the SQL queries and shows the results |
| `clean-post.js` | Cleans old blog posts before they are shown |
| `sandbox.html` | Supplied tool for trying out SQL queries |
