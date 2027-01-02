# Scanana
A quick, light, and simple document scanner

This project used to be a macOS text scanning utility, but that purpose turned out to be something I didn't quite need, and was also long superceded by extensions in utilities like Raycast or Vorssaint. Instead, I'm reusing the name (and whatever code I can keep) to create an iOS document scanner, because I feel like learning about basic OCR and image warping APIs would be nice.

Name was because I like bananas. And it works out with all my recent apps having an egg-like colour palette.

## Todo List
- [x] Camera access
- [x] Feeding the camera feed to a quadrilateral identifying model
- [x] Warping the image given the quadrilateral
- [x] Auto-capture
- [x] Exporting images as a series of images or as a PDF
- [x] Persistence of captures
- [x] Editing prior captures

Common scanner features that I probably won't implement:
- Image rotation
- Filters
- OCR
