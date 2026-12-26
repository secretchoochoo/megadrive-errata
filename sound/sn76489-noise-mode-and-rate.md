---
id: "sound-sn76489-noise-mode-and-rate"
title: "SN76489 noise generator controls"
area: "sound"
evidence: "community"
agreement: "consistent"
---

# SN76489 noise generator controls

The noise generator has one feedback-select bit: 0 gives periodic noise and 1 gives white noise. Two further bits select the noise shift rate: three fixed rates (low, medium, high) or the rate of one of the tone generators. The noise channel has its own volume control.

## Sources

- *The SN76489 Sound Chip (excerpt)* (unknown), p.1. Inventory: `The_SN76489_Sound_Chip.pdf`.

## Evidence

- Community: [Plutiedev, PSG noise channel](https://www.plutiedev.com/psg#noise). Noise is periodic or white, with three fixed rates or the rate of channel 2; written as $E0 to $E7.

## Notes

The excerpt does not say which register bits are tapped by the feedback.
