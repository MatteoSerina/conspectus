# product-identity Specification

## Purpose

The visual identity of Conspectus: the icon files of the repository and the shape of the mark that the panel and the icons share.

## Requirements

### Requirement: Icon files

The repository SHALL provide the Conspectus icon in `assets/`: `icon.svg` on a light tile, `icon-dark.svg` on a dark tile, `mark.svg` without a tile, `mark-mono.svg` in one color, and `icon.png` and `icon-dark.png` at 512 × 512 pixels.

#### Scenario: Files present

- **WHEN** a contributor lists `assets/`
- **THEN** the folder contains the six files, and each SVG file has the title "Conspectus"

#### Scenario: One color

- **WHEN** a page shows `mark-mono.svg` inside text of any color
- **THEN** the mark takes the color of the text, because it uses `currentColor`

### Requirement: Icon geometry

The mark SHALL be a 3 by 3 grid of rounded square cells shaped like the letter C: the top row, the left cell of the middle row and the bottom row are filled, the center and the right cell of the middle row are empty, and the top right cell has the accent color.

#### Scenario: Same mark everywhere

- **WHEN** someone compares `assets/mark.svg` with the mark in the panel
- **THEN** both show the same seven cells, with the accent on the top right cell
