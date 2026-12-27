# 13 primes for 145 models

**Toni Mladenovski and Mihail Mladenski** · EIT Networks LLC, USA

[Poster and animation · Zenodo](https://doi.org/10.5281/zenodo.25672661) · [Paper XX · R08](https://doi.org/10.5281/zenodo.25672880) · [Author ORCID](https://orcid.org/0009-0009-8343-662X)

[Open the clickable poster](https://eit-orbitos.github.io/bsd-conductor-windows/) · [Scan a large QR code](https://eit-orbitos.github.io/bsd-conductor-windows/#scan)

Each ring shows one of the 28 smallest sets of primes that work for all 145 selected models in *Conductor windows and saturation at two for rational points on elliptic curves*. Read across the 20 prime positions. Each ring lights up 13 positions. The four gold columns (17, 37, 47 and 79) light up in every ring. The prime 41 appears in only one ring.

Tap the poster or scan its QR code to open Paper XX R08 on Zenodo. Appendix B describes the Lean 4 checks for Proposition 10.

[![Holographic poster with a QR code for Paper XX R08](../docs/Paper_XX_Hologram_R08.png)](https://doi.org/10.5281/zenodo.25672880)

- [R08 mobile PNG](../docs/Paper_XX_Hologram_R08.png) · [High-resolution PNG](../docs/Paper_XX_Hologram_R08_HD.png) · [R08 QR image](../docs/Paper_XX_R08_QR.png)

## Original poster and animation

The [original clickable poster](https://eit-orbitos.github.io/bsd-conductor-windows/r07.html) and its QR code open [Paper XX R07](https://doi.org/10.5281/zenodo.25672177).

- [R07 mobile PDF](Paper_XX_Mobile.pdf) · [R07 mobile PNG](Paper_XX_Mobile.png) · [R07 QR image](Paper_XX_R07_QR.png)
- [A2 poster](Paper_XX_Hologram_A2.pdf) and [300 dpi PNG](Paper_XX_Hologram_300dpi.png)
- [20-second silent animation](Paper_XX_Hologram.mp4)
- [Interactive HTML](Paper_XX_Hologram.html) · Download the raw file and open it locally to explore the rings.
- [SHA-256 for the four original Zenodo files](SHA256SUMS.txt) · Run `sha256sum -c SHA256SUMS.txt` in this directory.

The QR code takes readers to the source paper. Cite the [poster DOI](https://doi.org/10.5281/zenodo.25672661) for these visualizations.

## Reproduce the finite checks

From the repository root, with Python 3 and Lean 4.20.0 on the path, run

```sh
bash lean/check.sh
```

The two Python generators check the pinned R07 supplement against the Lean input files. They reduce 2,951 supports to 81 inclusion-minimal constraints and test the finite search, including all 1,048,576 subsets of the pool. The Lean files use the standard distribution without Mathlib.

- [Poster.lean](../lean/Poster.lean) checks the 28 distinct rows, their sizes, support coverage, 364 lit positions, prime frequencies and the common columns.
- [Bounds.lean](../lean/Bounds.lean) checks equalities on packed tables for the 65,536 assignments remaining after fixing the four singleton choices. The feasible mask below size 13 is empty. At size 13 it equals the mask of the listed rows.
- [Codespaces verification log](../lean/verification.txt) records the toolchain, the data checks and the axiom reports for all 18 statements.

The formal results concern the fixed lists and encoded tables. The interpretation of the encoding, the conversion of the source data and the underlying arithmetic of elliptic curves are outside these Lean proofs. No general BSD claim follows from this computation.

## Licenses

The poster artwork, including PDF, PNG and its interactive rendering, and the video are licensed under [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/). The original software, including the interactive code, Lean sources and verification scripts, is licensed under the [PolyForm Noncommercial License 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0/). The source preprint and its supplement retain their existing terms.
