clear
close all
clc
addpath("plotCurve\Class\")
addpath("plotCurve\ULAOP\")
addpath("A10\")

%% Data Reading

RFB_DATA_PATH = 'C:\Users\sebas\MATLAB Drive\ASSIGNMENTS\Assignment 2\A5\A5_SliceRf.rfb';
Nlines=129; % number of lines in the image
PRF = 4000; % Hz

% sampling frequency
%fs=50e6;
% propagating medium S.O.S.
c0=1546;
% transmit offset in m
OffSet=0.002;
% Pitch in mm
Pitch=0.245;
% nPri = numero di linee totali (frame * nlinea/frame)
DataObj=DataUlaopPostBeamforming(RFB_DATA_PATH);

Read(DataObj,'firstPri',1,'nPri',GetTotalPri(DataObj)); % Read all the available PRIs
[nGate, nPri] = size(DataObj.LastReadData); %extract the number of gate and the number of pris
time = DataObj.LastReadTime(1)+(0:nGate-1)/DataObj.fs; %time axis
txfreq=DataObj.uop.item0.txsettings.txfreq.num; 
txnc=DataObj.uop.item0.txsettings.txnc(1).num;
fs = DataObj.fs;
rf=DataObj.LastReadData;

%% initial filtering: bandpass + average between frames

pulseLength=(1/txfreq)*txnc;
fullBandWidth=2*(1/pulseLength);

fc_low = txfreq-(fullBandWidth/2); 
fc_high = txfreq+(fullBandWidth/2); 
            
Wn = [fc_low, fc_high] / (fs / 2); % Normalize frequencies to Nyquist (fs/2)
    
% Design the Butterworth band-pass filter
filter_order = 5; % Define the order of the Butterworth filter
[b, a] = butter(filter_order, Wn, 'bandpass'); % Design a band-pass filter

rf_filtered=zeros(nGate,nPri);

for line=1:size(rf,2)
    rf_filtered(:,line)=filter(b,a,rf(:,line));
end

figure;
imagesc(rf_filtered);
%%
StartingLine = 47;
nFrames = floor((nPri-StartingLine) / Nlines);

matrix3D = zeros(nGate, Nlines, nFrames);  % Inizialization
for frameIndex = 1:nFrames
        matrix3D(:, :, frameIndex) =  rf_filtered(:,StartingLine+(frameIndex-1)*Nlines:StartingLine+(frameIndex)*Nlines-1 ); 
end

rf_filtered_averaged = mean(matrix3D,3);

%%

figure;
imagesc(rf_filtered_averaged);

figure;
imagesc(matrix3D(:,:,1));

figure;
imagesc(rf(:,StartingLine:StartingLine+Nlines-1));


%% Extract a line of the image

figure;
plot(abs(hilbert(matrix3D(:,68,1))));
hold on
plot(matrix3D(:,68,1));
hold off

figure;
plot(abs(hilbert(rf_filtered_averaged(:,68))));
hold on
plot(rf_filtered_averaged(:,68));
hold off


%% FRAME SELECTION 
close all

xaxis= 0:Pitch:Pitch*Nlines;
xaxis= xaxis-xaxis(round(length(xaxis)/2));
zaxis=0:1/fs:(size(rf,1)-1)/fs; % tempo va da 0 al tempo che ci metto a scorrere tutte le 2048 linee
zaxis=zaxis*c0/2; % s=v*t -> fast time

%figure;
%imagesc(xaxis,zaxis,20*log10(abs(Frame1))); colorbar;
Frame1Envelope=zeros(nGate,Nlines);
for f=1:Nlines
    Frame1Envelope(:,f)=abs(hilbert(rf_filtered_averaged(:,f)));
end

figure;
plot(Frame1Envelope(:,68));
hold on
plot(rf_filtered_averaged(:,68));
legend('con envelope','senza envelope')
hold off


figure;
plot(Frame1Envelope(:,118));
hold on
plot(Frame1Envelope(:,68));
legend('senza canale','con canale')
hold off

figure;
%imagesc(xaxis,zaxis*100,Frame1Envelope);

imagesc(rf_filtered_averaged);

%% TIME WINDOWING 
Frame1TW = rf_filtered_averaged(4120:4180,:);
figure;
imagesc(rf_filtered_averaged);
rf_filtered_averaged_crop=Frame1Envelope(:,1:110);


%% FREQUENCY ZERO PADDING
% Frame1fft=fft(Frame1TW,[],1);
% figure;
% imagesc(20*log10(abs(Frame1fft)));
% Frame1fftzp = zeros(122,129);
% Frame1fftzp(1:61,:)=Frame1fft;
% figure;
% imagesc(20*log10(abs(Frame1fftzp))); colorbar;
% Frame1fzp=ifft(Frame1fftzp);
% figure;
% imagesc(20*log10(abs(Frame1fzp)));
%% WINDOWED FRAME REALLIGNMENT
close all
x1=[126,15];
x2=[2,24];
m=(15-24)/(126-2);
Frame1fzpS=zeros(6400,110);
for j = 1:110
    if j >= 75 % 
        m_local = -0.04; 
    else
        m_local = -0.06;
    end
    
    shift_val = round(-m_local * (j - 1));
    Frame1fzpS(:, j) = circshift(rf_filtered_averaged_crop(:, j), shift_val);
end
Frame1fzpS_smoothed = smoothdata(Frame1fzpS, 2, 'movmean', 4);

figure;
imagesc(Frame1fzpS_smoothed); colorbar;
%imagesc(xaxis,zaxis,20*log10(abs(Frame1))); colorbar;
% figure;
% Frame1fzpS=abs(hilbert(Frame1fzpS));
% imagesc(20*log10(Frame1fzpS(:,70))); colorbar;
%%
% p1=[126,15];
% p2=[2,24];
% m=(p2(2)-p1(2))/(p2(1)-p1(1));
% m=-10;
% pa=[1, 1];
% shifted=zeros(2*12800, Nlines);
% shifted(1:12800,1)=Frame12TWzp(:,1);
% for j=2:Nlines
%  c=ceil(m*(pa(1)-j));
%  for i=1:12800
%      y=i+c;
%      shifted(y, j)=Frame12TWzp(i,j);
%  end
% end
% figure;
% imagesc(20*log10(abs(shifted(:,:))));
% shiftedTW=zeros(12800,129);
% shiftedTW=shifted(1400:12500,:);
% imagesc(20*log10(abs(shiftedTW(:,:))));
%% TIME ZERO PADDING 
%  Frame12TWzp = zeros(12800,129);
%  Frame12TWzp(8240:8361,:) = Frame1fzpS;
%  figure;
%  imagesc(20*log10(abs(Frame12TWzp))); colorbar;
%  %%
%  figure;
%  plot(20*log10(abs(Frame12TWzp(:,70))));
%  hold on 
%  plot(20*log10(abs(Frame12TWzp(:,2))));
%  hold off
% %% BANDPASS FILTER and ENVELOPE DETECTION 
% FFTFrame1 = fft(Frame12TWzp);
% 
% figure;
% imagesc(20*log10(abs(FFTFrame1)));colorbar;


%%
%FFTFrame1(1:300,:) = 0;
%FFTFrame1(12500:end,:) = 0;

% Frame1Env = ifft(FFTFrame1);
% 
% figure;
% imagesc(abs(Frame1Env));
% %%
% Frame1EnvCut=Frame1Env(:,35:100);
% zaxis=0:1/fs:(size(Frame1Env,1)-1)/fs;
% figure;
% imagesc(35:100,(zaxis/4),(abs(Frame1EnvCut)));
% %% ARRIVAL TIME AS A FUNCTION OF THE LATERL DIRECTION 
% % Frame1EnvCut= Frame12TWzp(:,35:100);
% % Frame1EnvCut=hilbert(Frame1EnvCut);
% % figure;
% % imagesc(35:100,zaxis/4,abs(Frame1EnvCut));
% %%
% figure;
% plot(abs(Frame1(:,2)));
%  hold on
%  plot(abs(Frame1EnvCut(:,2)));
% % plot(abs(Frame1EnvCut(:,65)));
%  hold off
%%
clear y
close all

[x,y] = max(Frame1fzpS_smoothed(:,10:end));
y(71:82)= y(71:82)+2;
figure;
plot(y);
%y sono i gate
figure;
y=y/(fs*2);
%y=0.0625./y;
%y=(0.063*2*fs)./y;
%y=y*fs;
%min_y=min(y);
%y=y-min(min_y);
%tempo in microsecondi

y_smooth = sgolayfilt(y, 3, 11); % (ordine, finestra)
plot(y_smooth);
% y= inverti_valori(y);
% figure;
% plot(y);

%% SMOOTH THE DATA 
% FFTy = fft(y);
% 
% figure()
% plot(abs(FFTy));
% %%
% FFTy(1,1:2)=0;
% %FFTy(1,120:end)=0;
% 
% % hold on;
% % plot(abs(FFTy));
% % hold off;
% 
% y = abs(ifft(FFTy));
% 
% figure;
% plot(y);
%% CREATE THE SINOGRAM 
%Ymatrix = zeros(40,66);
Ymatrix = zeros(360,101);
Ymatrix(1,:) = y_smooth;
for i = 1:360
    Ymatrix(i,:) = y_smooth;
end
figure;
x_pri=6*Pitch:Pitch:110*Pitch;
x_pri= x_pri-x_pri(round(length(x_pri)/2));
y_angles=1:360;


imagesc(x_pri,y_angles,Ymatrix);%clim([152 1522]);
xlabel('[mm]');
ylabel('illumination angles');

[num_angles,n_detectors]=size(Ymatrix);
image_size=[n_detectors,n_detectors];

angles = linspace(0, 180, 360);

path_length = 0.063; % 6.3 cm in metri
SoS_image = reconstruct_SoS(Ymatrix', 180/360:180/360:180, n_detectors, 0.0625);




%%
close all;

% Parametri
[num_angles,n_detectors]=size(Ymatrix);
image_size=[n_detectors,n_detectors];

angles = linspace(0, pi, num_angles);
detector_positions = ((0:n_detectors-1) - (n_detectors-1)/2) * Pitch*10e-3;

% Ricostruzione

SoS_image = backProjection(Ymatrix, angles,image_size,detector_positions);
% Visualizzazione
figure;
imagesc(SoS_image);
colorbar;
title('Speed of Sound Reconstruction via Back-Projection');


%% APPLY THE INVERSE RADON TRANSFORM 

Ymatrix=1./Ymatrix;

Image1 = iradon(Ymatrix',180/360:180/360:180); % salti di 9°
%theta = linspace(0, 180, size(Ymatrix, 1));
%Image1(Image1 < 1e-6) = NaN;
%Image1 = iradon(Ymatrix', theta, 'linear', 'Ram-Lak', 1.0, 256);
%Image1=1./Image1;
%Image1=inverti_valori(Image1);
%Image1=Image1*3700925231;
%Image1=Image1*0.0005919621;
%Image1(Image1 < 1e-4) = NaN;

x_cm = linspace(-3.15, 3.15, 256);
y_cm = linspace(-3.15, 3.15, 256);



% IMAGE VISUALIZATION 

Image1=Image1*9.8;


figure;
imagesc(Image1);
colorbar;
clim([1480 1550]);






%% funzioni



% Funzione per calcolare l'inverso gestendo il caso di 0
function matrice_inversa = inverti_valori(matrice)
    % Utilizziamo l'operatore element-wise './' per evitare la divisione per zero
    % Se l'elemento è zero, impostiamo manualmente l'inverso a zero
    matrice_inversa = zeros(size(matrice)); % Preallocazione della matrice inversa
    for i = 1:numel(matrice)
        if matrice(i) ~= 0
            matrice_inversa(i) = 1 / matrice(i);
        else
            matrice_inversa(i) = 0; % Puoi scegliere come gestire gli zeri
        end
    end
end

function reconstructed_image = backProjection(Ymatrix, angles, image_size,detector_positions)

    % Inizializza immagine ricostruita
    reconstructed_image = zeros(image_size);
    
    % Coordinate dell'immagine
    [x_grid, y_grid] = meshgrid(linspace(-1,1,image_size(2)), linspace(-1,1,image_size(1)));
    
    % Loop su ogni angolo di proiezione
    for i = 1:length(angles)
        theta = angles(i);
        
        % Rotazione delle coordinate
        x_rot = x_grid * cos(theta) + y_grid * sin(theta);
        
        % Interpolazione dei dati di proiezione
        projection = Ymatrix(i, :);
        interp_values = interp1(detector_positions, projection, x_rot, 'linear', 0);
        
        % Somma dei valori interpolati
        reconstructed_image = reconstructed_image + interp_values;
    end
    
    % Normalizzazione
    reconstructed_image = reconstructed_image / length(angles);
    
 end

 function img = simpleBackProjection(sinogram, angles)

    % Dimensioni
    [num_angles, num_detectors] = size(sinogram);
    img_size = num_detectors;
    img = zeros(img_size);

    % Centro dell'immagine
    center = floor(img_size / 2) + 1;

    % Loop su ogni angolo
    for i = 1:num_angles
        theta = angles(i);
        projection = sinogram(i, :);

        % Crea immagine con la proiezione replicata su tutte le righe
        proj_img = repmat(projection, img_size, 1);

        % Ruota l'immagine secondo l'angolo
        rotated = imrotate(proj_img, rad2deg(theta), 'crop');
      

        % Somma alla ricostruzione
        img = img + rotated;
    end

    % Normalizza
    img = img / num_angles;
end


function BPI = myFilteredBackprojectionCentralSlice(sinogram,thetas)
% filtered back projection in frequency domain using central slice theorem
% Input:
%   sinogram: [Ndet x Nangles] (each column a projection)
%   thetas:   vector of projection angles in degrees
% Output:
%   BPI: reconstructed image [N x N] (SoS image)

warning('This implementation using the central slice theorem is sensitive to discretization effects.');

% sizes
N = size(sinogram,1);            % number of detector samples (assume square output N x N)
M = length(thetas);              % number of angles
thetas = (pi/180)*thetas(:);     % radians, column

% frequency sample indices (centered)
k = (-floor(N/2)):(ceil(N/2)-1);   % length N
% ramp filter
ramp = abs(k);

% Pre-allocate complex 2D Fourier domain (centered)
F2 = complex(zeros(N,N));

mid = (N+1)/2;

% Loop over angles
for ia = 1:M
    theta = thetas(ia);

    % 1D FFT of projection (centered)
    p = sinogram(:,ia);
    P = fftshift( fft( p ) );

    % apply ramp filter
    Pf = P(:) .* ramp(:);

    % map frequencies to 2D Fourier coords
    kx = round( mid + k * cos(theta) );
    ky = round( mid + k * sin(theta) );

    % keep only those inside image bounds
    valid = (kx >= 1) & (kx <= N) & (ky >= 1) & (ky <= N);
    kx_valid = kx(valid);
    ky_valid = ky(valid);
    Pf_valid = Pf(valid);

    % accumulate one by one (avoids dimension mismatch)
    for n = 1:numel(Pf_valid)
        F2(kx_valid(n), ky_valid(n)) = F2(kx_valid(n), ky_valid(n)) + Pf_valid(n)/M;
    end
end

% convert to spatial domain
img = ifft2( ifftshift(F2) );
BPI = real(img);

% display
figure; imagesc(BPI); axis image; colormap gray;
title('Reconstructed image (central-slice, nearest-neighbor mapping)');

end

function SoS_image = reconstruct_SoS(Ymatrix, angles, image_size, path_length)
    % Ymatrix: [num_detectors x num_angles] con ToF in secondi
    % angles:  vettore degli angoli in gradi
    % image_size: numero di pixel (es. 100 per 100)
    % path_length: distanza percorsa in metri (es. 0.063 per 6.3 cm)

    % Step 1: ricostruzione della slowness (t/L)
    slowness_projections = Ymatrix / path_length; % s/m

    % Step 2: backprojection filtrata
    slowness_img = iradon(slowness_projections, angles, 'linear', 'Ram-Lak', 1.0, image_size);

    % Step 3: conversione slowness → SoS
    SoS_image = 1 ./ slowness_img; % m/s

    % Visualizzazione
    figure;
    imagesc(SoS_image);
    colorbar;
    title('Reconstructed Speed of Sound (m/s)');
    axis image;
end


