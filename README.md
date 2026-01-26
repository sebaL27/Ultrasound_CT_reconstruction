# Ultrasound Tomography 

### Author: Sebastiano Lonardi

Ultrasound tomography is an imaging modality that differs fundamentally from conventional pulse‑echo ultrasound. Instead of relying on echoes returning to the same transducer, tomography uses multiple transmitter–receiver pairs arranged along known propagation paths. By measuring the time of flight (ToF) for each path, it becomes possible to reconstruct a speed‑of‑sound map of the object under investigation.

In this project, the ULA‑OP research platform was used to acquire tomographic data from a tissue‑mimicking phantom containing two cylindrical water‑filled channels. The goal was to define the imaging modality, acquire the RF data, construct the synogram, and finally reconstruct the speed‑of‑sound image.

## Introduction to Ultrasound Tomography

Unlike echo‑mode imaging, tomography benefits from having multiple sensors and known distances between transmitters and receivers. For each illumination angle, the system measures the travel time of the acoustic wave. These measurements are placed into a 2D matrix known as the synogram, where each column corresponds to an illumination angle and each row corresponds to a propagation path.

<img width="273" height="235" alt="image" src="https://github.com/user-attachments/assets/d2972342-2b12-4cfa-8f5f-692684d9c810" />


## Imaging Modality and Acquisition Settings

The imaging modality was defined by selecting the transmission and reception parameters. Since the phantom contains static structures, high temporal resolution was unnecessary. The channels were close to the probe, so no time‑gain compensation was applied.

A short pulse of 3 cycles at 8 MHz was used, under the assumption that it would improve axial resolution. No transmit focus was applied, as tomography does not rely on pulse‑echo focusing; instead, spatial resolution depends on the density of acquired lines. A total of 129 lines were acquired.



## Post‑Processing Pipeline

1. Band‑Pass Filtering and Frame Reorganization

The raw RF acquisition was reorganized into frames and visualized after applying a band‑pass filter in fast time. This step isolates the useful frequency content and removes low‑frequency drift and high‑frequency noise. The frames are then averaged to obtain a low noise single frame.

<img width="332" height="260" alt="image" src="https://github.com/user-attachments/assets/60bb26dc-c012-4996-988f-78d9286b0bdf" />
<img width="332" height="260" alt="image" src="https://github.com/user-attachments/assets/32167d5c-c5c5-4295-a8b6-b14f4e852748" />


During this stage, it became evident that the probe had been oriented incorrectly. Leaving the data uncorrected would have produced misleading ToF measurements, especially on the right side of the image.

<img width="332" height="260" alt="image" src="https://github.com/user-attachments/assets/619e4639-70bb-4c2c-b552-caf2dbb1b069" />
<img width="332" height="260" alt="image" src="https://github.com/user-attachments/assets/d12f7e28-d000-4701-9d8b-b89e6c7305d3" />



2. Envelope Detection and Time‑Axis Conversion

To extract the true time of flight for each line, an envelope detection was applied to the RF signals. This allowed the identification of the maximum amplitude point, corresponding to the arrival of the transmitted pulse.

The depth axis (originally in nGates) was converted into time using:

$$ [ t = \frac{\text{nGate}}{2 f_s} ] $$

where ( f_s ) is the sampling frequency.

<img width="332" height="260" alt="image" src="https://github.com/user-attachments/assets/d67473fd-6f7a-4fa6-8928-6c7a1283b3c4" />


Synogram Construction

For each illumination angle, the gate corresponding to the envelope maximum was selected and converted into a travel time. Because the transducer was not physically rotated and the phantom was symmetric, the synogram was constructed by replicating the same set of measurements across 360 angles.

<img width="233" height="260" alt="image" src="https://github.com/user-attachments/assets/f70b4c89-cb4f-42bc-951f-0672d89e4f8a" />


Reconstruction of the Speed‑of‑Sound Image

To reconstruct the final image, a reference travel time—corresponding to propagation through homogeneous gel—was subtracted from the synogram to obtain a differential time‑delay synogram:

$$ [ \Delta t(\theta, r) = t_{\text{measured}}(\theta, r) - t_{\text{reference}}(r) ] $$

This differential synogram was then filtered using a Ram‑Lak filter, a ramp filter commonly used in CT reconstruction, to stabilize the inversion and reduce artifacts.

A backprojection algorithm was applied to obtain a slowness image:

$$ [ s(x, y) = \frac{1}{c(x, y)} ] $$

Finally, the reference speed of sound was added back to obtain the reconstructed speed‑of‑sound map, which clearly reveals the two cylindrical channels.

<img width="233" height="260" alt="image" src="https://github.com/user-attachments/assets/e255e975-d156-4d55-a195-d18a0c2dc3b3" />


Conclusions

The project successfully demonstrated the complete workflow of ultrasound tomography, from acquisition to reconstruction. Despite the deterioration of the phantom affecting the second channel, the final speed‑of‑sound image clearly captured the structure of the phantom. The assignment highlighted the importance of correct probe orientation, appropriate parameter selection, and careful post‑processing.

The final result validates the methodology and provides a solid foundation for more advanced tomographic imaging techniques.

---
