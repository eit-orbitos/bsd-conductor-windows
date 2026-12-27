# Conductor windows and saturation at two for rational points on elliptic curves

**Toni Mladenovski and Mihail Mladenski** · EIT Networks LLC, USA

[Paper XX · R08](https://doi.org/10.5281/zenodo.25672880) · [PDF](Paper_XX_R08.pdf) · [Supplement](Paper_XX_R08_Supplement.zip) · [SHA-256](Paper_XX_R08_SHA256SUMS.txt) · [Toni Mladenovski on ORCID](https://orcid.org/0009-0009-8343-662X)

## Finite certificates in Lean 4

For the 145 selected models and the fixed pool of 20 primes, exactly 28 lists of 13 primes suffice. No smaller list works for all 145. Appendix B on page 23 of R08 explains how the two Lean files check the supplied lists and encoded tables for Proposition 10.

- [Poster.lean](lean/Poster.lean) checks the lists, coverage and common primes.
- [Bounds.lean](lean/Bounds.lean) checks the two masks for the minimum and the complete list of minimum indices.
- [GitHub Codespaces log](lean/verification.txt) records 18 declarations checked in Lean 4.20.0, including the axiom report for each one.

From the repository root, run `bash lean/check.sh` with Lean 4.20.0 and Python 3.12. The Python programs check the reduction of the published data and the exhaustive count. The Lean proofs cover the fixed finite lists and encoded tables. The elliptic curve computations and the general BSD conjecture are outside these proofs.

[Paper XX · R07](https://doi.org/10.5281/zenodo.25672177) remains the exact input release used by the scripts. Its [PDF](Paper_XX_R07.pdf) and [supplement](Paper_XX_R07_Supplement.zip) are preserved here.

## Poster and animation

[Open the clickable poster](https://eit-orbitos.github.io/bsd-conductor-windows/) · [Enlarge the QR code](https://eit-orbitos.github.io/bsd-conductor-windows/#scan) · [Zenodo poster and video](https://zenodo.org/records/25672661) · [Poster files](poster/)

Tap the poster or scan its QR code to open R08 on Zenodo. [Download the R08 PNG](docs/Paper_XX_Hologram_R08_HD.png) · [Original R07 poster](https://eit-orbitos.github.io/bsd-conductor-windows/r07.html)

[![Holographic poster with QR code for Paper XX R08](docs/Paper_XX_Hologram_R08.png)](https://doi.org/10.5281/zenodo.25672880)

The preprints, poster artwork and video are licensed under [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/). The authors’ original software is licensed under the [PolyForm Noncommercial License 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0/). Third-party material retains its own terms.
