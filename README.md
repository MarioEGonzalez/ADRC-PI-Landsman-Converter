
\documentclass[electronics,article,submit,moreauthors]{Definitions/mdpi} 










\firstpage{1}
\makeatletter
\setcounter{page}{\@firstpage}
\makeatother

\MSidnumber{0}
\pubvolume{1}
\articlenumber{0}
\pubyear{2027}
\copyrightyear{2027}
\datereceived{}
\datedecision{}
\dateaccepted{}
\datepublished{}



\usepackage{siunitx}

\sisetup{
    detect-all,
    per-mode=symbol,
    output-decimal-marker={.}
}

\usetikzlibrary{
    arrows.meta,
    positioning,
    calc,
    fit,
    backgrounds,
    shapes.geometric,
    shapes.misc,
    decorations.pathreplacing,
    matrix
}

\newcommand{\ADRC}{\mathrm{ADRC}}
\newcommand{\ESO}{\mathrm{ESO}}
\newcommand{\IAE}{\mathrm{IAE}}
\newcommand{\ISE}{\mathrm{ISE}}
\newcommand{\ITAE}{\mathrm{ITAE}}
\newcommand{\ITSE}{\mathrm{ITSE}}
\newcommand{\sat}{\operatorname{sat}}

\definecolor{methodblue}{RGB}{45,78,120}
\definecolor{methodlightblue}{RGB}{232,240,250}
\definecolor{methodviolet}{RGB}{112,82,150}
\definecolor{methodlightviolet}{RGB}{242,235,250}
\definecolor{methodgreen}{RGB}{48,115,85}
\definecolor{methodlightgreen}{RGB}{232,245,237}
\definecolor{methodorange}{RGB}{190,115,45}
\definecolor{methodlightorange}{RGB}{255,242,224}
\definecolor{methodgray}{RGB}{85,95,105}


\Title{Active Disturbance Rejection Control for a Non-Minimum-Phase Landsman DC--DC Converter: Dynamic Characterization and Comparative Performance Assessment}


\newcommand{\orcidauthorA}{0000-0002-0591-1423}
\newcommand{\orcidauthorB}{0000-0002-1557-5929}
\newcommand{\orcidauthorC}{0000-0003-2710-120X}



\Author{
Mario Eduardo Gonz\'alez Ni\~no \authormark{1,2,*}\orcidA{},
Edwin Francis C\'ardenas Correa \authormark{5},
Edgar Absal\'on Torres Barahona \authormark{5},
Luis David Patarroyo Guti\'errez \authormark{3}\orcidB{} and
Oscar Humberto Sierra Herrera \authormark{3,4}\orcidC{}
}
\AuthorNames{Mario Eduardo González Niño, Edwin Francis Cárdenas Correa, Edgar Absalón Torres Barahona, Luis David Patarroyo Gutiérrez and Oscar Humberto Sierra Herrera}



\address{%

\affiliation{1}{
Energy and New Technologies Research Group (GENTE),
Department of Electromechanical Engineering,
Duitama Sectional Faculty,
Universidad Pedagógica y Tecnológica de Colombia (UPTC),
Duitama, Colombia;
marioeduardo.gonzalez@uptc.edu.co
}

\affiliation{2}{
Control, Data, and Artificial Intelligence (CoDAlab),
Department of Mathematics,
Escola d'Enginyeria de Barcelona Est (EEBE),
Campus Diagonal-Besòs (CDB),
Universitat Politècnica de Catalunya (UPC),
Barcelona, Spain
}

\affiliation{3}{
I2E Research Group,
Department of Electronic Engineering,
Faculty of Engineering,
Universidad Pedagógica y Tecnológica de Colombia (UPTC),
Tunja, Colombia
}

\affiliation{4}{
DSP Research Group,
Department of Electronic Engineering,
Sogamoso Sectional Faculty,
Universidad Pedagógica y Tecnológica de Colombia (UPTC),
Sogamoso, Colombia
}

\affiliation{5}{
Department of Electromechanical Engineering,
Universidad Pedagógica y Tecnológica de Colombia (UPTC),
Tunja 150003, Colombia;
edgar.torres@uptc.edu.co (E.A.T.B.);
edwin.cardenas01@uptc.edu.co (E.F.C.C.)
}

}


\corres{
Correspondence: marioeduardo.gonzalez@uptc.edu.co
}








\abstract{Voltage regulation of higher-order DC--DC converters is constrained by non-minimum-phase dynamics and disturbances in the control channel. This study investigates a nonlinear Active Disturbance Rejection Control (ADRC) architecture with additional integral action for a nominal 2~kW Landsman converter. An ideal averaged state-space model is derived and linearized to characterize the operating point, static gain, poles and right-half-plane zero. The controller is implemented in a switched MATLAB/Simulink model and compared with a fixed proportional--integral (PI) benchmark under a 48~V output-voltage measurement reference, a supply-voltage reduction from 36 to 28~V at 50~ms, and a shared realization of band-limited white noise injected at the control outputs. An exploratory integral-gain sweep is evaluated with common performance definitions. For the selected ADRC configuration, the integral absolute error, integral squared error, integral time-weighted absolute error and integral time-weighted squared error decrease by 26.90\%, 41.16\%, 18.47\% and 41.44\%, respectively, relative to PI over the 100~ms simulation. Post-disturbance integral absolute and squared errors decrease by 12.23\% and 17.37\%, while full-record control-signal total variation decreases by 3.04\%. The results demonstrate improved regulation for the evaluated configuration and disturbance realization without a corresponding increase in sampled control variation. Because the controller was selected using the same scenario, the comparison is exploratory rather than an independent robustness validation. The model and numerical post-processing provide a reproducible basis for further controller assessment.}
\keyword{active disturbance rejection control; Landsman converter; DC--DC converters; non-minimum-phase systems; extended state observer; integral action; disturbance rejection; voltage regulation}
\begin{document}

\section{Introduction}
\label{sec:introduction}
The integration of renewable energy sources, energy storage, electric mobility and distributed DC power architectures requires power converters capable of maintaining suitable voltage levels under changing operating conditions. Pulse-width modulation (PWM) and proportional--integral (PI) control remain established approaches because of their implementation simplicity and well-developed design procedures \cite{r1,r12}. However, the performance of a controller designed around a nominal operating point can deteriorate under external disturbances and changes in converter dynamics.

Higher-order converter topologies are particularly relevant in this context. The Landsman converter contains two inductors and two capacitors, introducing interacting energy-storage dynamics. Landsman-based configurations have been investigated for lighting, brushless DC motor drives, power-factor correction, electric vehicle charging and photovoltaic applications \cite{r2,r5,r6,r7,r8,r9,r10}. Modeling and experimental investigations of Landsman-based charging systems further motivate the study of suitable voltage-regulation strategies \cite{Bag2024Landsman}. For the nominal topology examined here, the duty-to-voltage transfer function exhibits a right-half-plane (RHP) zero. Such non-minimum-phase (NMP) dynamics constrain the achievable feedback response and limit the direct transfer of control-design results obtained for simpler converters.

Active Disturbance Rejection Control (ADRC) represents unmodeled dynamics and external disturbances through an augmented state estimated by an extended state observer (ESO) \cite{Han2009ADRC,Huang2014ADRC}. This framework reduces the amount of plant information explicitly used in the control law. Bandwidth parameterization provides one systematic approach to tuning observer and controller gains \cite{Gao2003Bandwidth}. Nevertheless, disturbance compensation does not eliminate the physical limitations imposed by RHP zeros. Model-assisted ADRC and plant-reconstruction approaches have therefore been investigated specifically for NMP systems \cite{Sun2016NMPADRC,Liu2023NMPADRC}. Studies on Boost and SEPIC converters likewise illustrate the importance of accounting for converter dynamics and sensitivity constraints when implementing ADRC \cite{Ahmad2019BoostADRC,Kumar2024SEPICADRC,r3}.

A further issue is the balance between tracking accuracy and control-action variability. Observer-based compensation may improve disturbance rejection but can also increase sensitivity to noise or introduce oscillations when gains are selected without regard to the plant and the actuator \cite{r13,r3}. Accordingly, voltage-error indices should be interpreted together with the behavior of the command sent to the converter. For the Landsman topology, the comparative implications of these trade-offs merit topology-specific investigation.

This work studies a nonlinear ADRC implementation augmented by a separate integral tracking-error path. The study is simulation-based: it combines an ideal averaged model with a switched-circuit comparison under a common input-voltage disturbance and a common control-channel noise signal. The contributions are:
\begin{enumerate}
\item Derivation and numerical characterization of the nominal Landsman model, including the sign convention, steady-state equilibrium, static gain and NMP zero.
\item Explicit documentation of the nonlinear ADRC architecture, including a three-state ESO, a discrete tracking differentiator (TD), nonlinear state-error feedback (NLSEF), disturbance compensation and additional integral action.
\item An exploratory integral-gain sensitivity study and a paired comparison with a fixed PI benchmark under identical nominal plant parameters, solver settings and injected noise realization.
\item Quantitative assessment of tracking-error accumulation, post-disturbance response and sampled control variation, with reproducible calculations from exported time series.
\end{enumerate}
The work does not assume that the selected controller is globally optimal or that a single realization establishes robustness. The analytical model and comparison protocol are described in Section~\ref{sec:methodology}; Section~\ref{sec:results} presents the results, Section~\ref{sec:discussion} discusses their implications, and Section~\ref{sec:conclusions} summarizes the conclusions.

\section{Materials and Methods}
\label{sec:methodology}
\subsection{Methodological Framework}
The procedure comprises (i) nominal operating-point definition and averaged modeling; (ii) small-signal characterization; (iii) implementation of the PI and integral-augmented nonlinear ADRC loops; (iv) exploratory adjustment of the ADRC integral gain with the PI gains held fixed; (v) paired switched-circuit simulations under a common voltage step and noise realization; and (vi) independent numerical evaluation of the exported output-voltage and control-command trajectories. Figure~\ref{fig:proposed_methodology} summarizes this procedure. The gain-selection and final comparison use the same scenario; no independent validation set is claimed.
\begin{figure}[H]
\centering
\resizebox{\linewidth}{!}{%
\begin{tikzpicture}[>=Latex,box/.style={draw=methodblue,fill=methodlightblue,rounded corners=1mm,text width=3.4cm,minimum height=1.45cm,align=center,font=\small},arr/.style={-{Latex},thick,draw=methodgray}]
\node[box] (a) {\textbf{1. Plant modeling}\\Nominal operating point};
\node[box,right=6mm of a] (b) {\textbf{2. Linearization}\\Poles, zero and gain};
\node[box,right=6mm of b] (c) {\textbf{3. Control design}\\PI and ADRC + integral action};
\node[box,below=7mm of c] (d) {\textbf{4. Gain exploration}\\Fixed PI benchmark};
\node[box,left=6mm of d] (e) {\textbf{5. Paired simulation}\\Common step and noise};
\node[box,left=6mm of e] (f) {\textbf{6. Evaluation}\\Error indices and control variation};
\draw[arr] (a)--(b);\draw[arr] (b)--(c);\draw[arr] (c)--(d);\draw[arr] (d)--(e);\draw[arr] (e)--(f);
\end{tikzpicture}}
\caption{Methodological framework for the analytical characterization and paired simulation-based evaluation of the Landsman converter.}
\label{fig:proposed_methodology}
\end{figure}
\subsection{Landsman Converter Modeling}
\label{sec:landsman_model}

\subsubsection{Converter Topology and Electrical Parameters}
\label{sec:landsman_topology}

The Landsman converter is a fourth-order DC--DC conversion
topology incorporating two inductors, two capacitors, a
controlled semiconductor switch, and a diode. Its multiple
energy-storage elements introduce interacting electrical
dynamics that must be considered when designing the
output-voltage regulation system.

The converter configuration corresponds to the nominal 2~kW system previously considered in \cite{Patarroyo2026_CukLandsman}. The saved comparative model contains two switched Landsman subsystems. Their RLC blocks specify $C_2=25$~$\mu$F and $R=1.152$~$\Omega$, which are used consistently in the analytical and switched-circuit descriptions.

Figure~\ref{fig:landsman} presents the electrical topology,
where $V_s$ denotes the input DC voltage, $L_1$ and $L_2$
are the inductors, $C_1$ and $C_2$ are the intermediate
and output capacitors, respectively, and $R$ represents
the equivalent resistive load.


\begin{figure}[H]
\centering

\includegraphics[width=0.85\linewidth]{figures/Landsman.png}

\caption{Electrical topology of the Landsman DC--DC converter
considered in this study. The converter incorporates four
energy-storage elements and a PWM-controlled switching stage.
Source: \cite{Patarroyo2026_CukLandsman}.}

\label{fig:landsman}
\end{figure}

The nominal electrical and operating parameters are summarized
in Table~\ref{tab:parametros}.

\begin{table}[H]
\caption{Nominal electrical and operating parameters used in the switched circuit
of the Landsman DC--DC converter.}
\label{tab:parametros}

\begin{tabularx}{\textwidth}{lCC}
\toprule

\textbf{Parameter} &
\textbf{Symbol} &
\textbf{Nominal Value} \\

\midrule

Input DC voltage
& $V_s$
& \SI{36}{\volt} \\

Reference output voltage
& $v_{C2}^{\star}$
& \SI{-48}{\volt} \\

Nominal output power
& $P_o$
& \SI{2}{\kilo\watt} \\

Switching frequency
& $f_s$
& \SI{50}{\kilo\hertz} \\

Input inductor
& $L_1$
& \SI{14.1}{\micro\henry} \\

Intermediate inductor
& $L_2$
& \SI{2.5}{\micro\henry} \\

Intermediate capacitor
& $C_1$
& \SI{238.2}{\micro\farad} \\

Output capacitor
& $C_2$
& \SI{25}{\micro\farad} \\

Load resistance
& $R$
& \SI{1.152}{\ohm} \\

\bottomrule
\end{tabularx}

\tablefooter{Source: stored RLC and PWM block parameters in \texttt{LANDSMAN\_simulink.slx}; the earlier description is given in \cite{Patarroyo2026_CukLandsman}.}

\end{table}


The nominal output power associated with the specified
output voltage and resistive load is

\begin{equation}
P_o =
\frac{v_{C2}^{2}}{R}.
\label{eq:output_power}
\end{equation}

Substitution of the nominal operating conditions yields

\begin{equation}
P_o =
\frac{48^{2}}{1.152}
\approx \SI{2000}{\watt},
\end{equation}

which is consistent with the nominal 2~kW operating
condition.

\subsubsection{Averaged State-Space Representation}
\label{sec:averaged_model}

To establish an analytical representation of the converter
dynamics, an ideal averaged model is formulated assuming
continuous conduction mode (CCM), ideal semiconductor devices,
and negligible parasitic resistances.

The state vector is defined as

\begin{equation}
\mathbf{x}(t)=
\begin{bmatrix}
i_{L1}(t) &
i_{L2}(t) &
v_{C1}(t) &
v_{C2}(t)
\end{bmatrix}^{\mathrm{T}},
\label{eq:state_vector}
\end{equation}

where the state variables use the signed current and voltage conventions of Figure~\ref{fig:landsman}. The physical output voltage is negative; the simulated feedback channel is positive during normal regulation.

Let $\alpha(t)\in[0,1]$ denote the PWM duty cycle.
The following ideal averaged equations are used as an independent analytical representation of the topology, not as a reconstruction of the switched solver implementation:

\begin{equation}
L_1\frac{di_{L1}}{dt}
=
V_s-(1-\alpha)v_{C1},
\label{eq:landsman_iL1}
\end{equation}

\begin{equation}
L_2\frac{di_{L2}}{dt}
=
V_s-v_{C1}-v_{C2},
\label{eq:landsman_iL2}
\end{equation}

\begin{equation}
C_1\frac{dv_{C1}}{dt}
=
(1-\alpha)i_{L1}+i_{L2},
\label{eq:landsman_vC1}
\end{equation}

and

\begin{equation}
C_2\frac{dv_{C2}}{dt}
=
i_{L2}-\frac{v_{C2}}{R}.
\label{eq:landsman_vC2}
\end{equation}

The resulting system can be expressed in nonlinear
state-space form as

\begin{equation}
\dot{\mathbf{x}}
=
\mathbf{f}(\mathbf{x},\alpha,V_s),
\label{eq:nonlinear_state_model}
\end{equation}

with the regulated output defined by

\begin{equation}
y(t)=v_{C2}(t)
=
\mathbf{C}_y\mathbf{x}(t),
\end{equation}

where

\begin{equation}
\mathbf{C}_y=
\begin{bmatrix}
0 & 0 & 0 & 1
\end{bmatrix}.
\end{equation}

Although the state equations are linear with respect to
individual state variables for a fixed duty cycle, the
products between $\alpha$ and the energy-storage states
introduce a bilinear structure. Consequently, the converter
dynamics depend on its operating point.

This representation provides an independent analytical
basis for investigating the influence of input-voltage
disturbances, duty-cycle variations, and electrical
parameter changes.


\subsubsection{Steady-State Operating Point}
\label{sec:operating_point}

At equilibrium, the derivatives of the state variables
are equal to zero. Therefore,

\begin{equation}
\dot{\mathbf{x}}_e=\mathbf{0}.
\end{equation}

From Equations~\eqref{eq:landsman_iL1}
and~\eqref{eq:landsman_iL2}, the intermediate capacitor
voltage is obtained as

\begin{equation}
v_{C1e}
=
\frac{V_s}{1-\alpha_e},
\label{eq:intermediate_voltage}
\end{equation}

and the output voltage is

\begin{equation}
v_{C2e}
=
V_s-v_{C1e}.
\end{equation}

Substituting Equation~\eqref{eq:intermediate_voltage}
yields the steady-state conversion relationship

\begin{equation}
v_{C2e}
=
-\frac{\alpha_e}{1-\alpha_e}V_s.
\label{eq:static_conversion}
\end{equation}

Accordingly, the ideal steady-state voltage conversion
ratio is

\begin{equation}
M(\alpha_e)
=
\frac{v_{C2e}}{V_s}
=
-\frac{\alpha_e}{1-\alpha_e}.
\label{eq:conversion_ratio}
\end{equation}

The negative sign indicates the inverting output-voltage
characteristic of the considered topology.

For the nominal input and output voltages,

\begin{equation}
V_s=\SI{36}{\volt},
\qquad
v_{C2e}=\SI{-48}{\volt},
\end{equation}

the corresponding equilibrium duty cycle is

\begin{equation}
\alpha_e
=
\frac{|v_{C2e}|}
{V_s+|v_{C2e}|}.
\label{eq:duty_equilibrium}
\end{equation}

Therefore,

\begin{equation}
\alpha_e
=
\frac{48}{36+48}
=
0.57143.
\label{eq:nominal_duty}
\end{equation}

The equilibrium values of the remaining states follow from
Equations~\eqref{eq:landsman_vC1}
and~\eqref{eq:landsman_vC2}:

\begin{equation}
i_{L2e}
=
\frac{v_{C2e}}{R},
\end{equation}

\begin{equation}
i_{L1e}
=
-\frac{i_{L2e}}{1-\alpha_e}.
\end{equation}

Table~\ref{tab:equilibrium} summarizes the corresponding
theoretical equilibrium conditions obtained from the ideal
averaged model.

\begin{table}[H]
\caption{Calculated nominal equilibrium conditions of the
ideal averaged Landsman converter.}
\label{tab:equilibrium}

\begin{tabularx}{\textwidth}{lCC}
\toprule

\textbf{Variable} &
\textbf{Symbol} &
\textbf{Value} \\

\midrule

Nominal duty cycle
& $\alpha_e$
& 0.57143 \\

Input inductor current
& $i_{L1e}$
& \SI{97.22}{\ampere} \\

Intermediate inductor current
& $i_{L2e}$
& \SI{-41.67}{\ampere} \\

Intermediate capacitor voltage
& $v_{C1e}$
& \SI{84}{\volt} \\

Output capacitor voltage
& $v_{C2e}$
& \SI{-48}{\volt} \\

\bottomrule
\end{tabularx}

\end{table}

These equilibrium values describe the nominal electrical
condition of the ideal converter. They should not be
interpreted as measured currents or experimental
steady-state results.

\subsubsection{Small-Signal Linearization}
\label{sec:small_signal_model}

The dynamic properties around the nominal operating point
can be investigated by introducing small perturbations
around the equilibrium variables:

\begin{equation}
\mathbf{x}
=
\mathbf{x}_e+\Delta\mathbf{x},
\end{equation}

\begin{equation}
\alpha
=
\alpha_e+\Delta\alpha,
\end{equation}

and

\begin{equation}
V_s
=
V_{se}+\Delta V_s.
\end{equation}

Applying first-order linearization to
Equation~\eqref{eq:nonlinear_state_model} yields

\begin{equation}
\Delta\dot{\mathbf{x}}
=
\mathbf{A}\Delta\mathbf{x}
+
\mathbf{B}_{\alpha}\Delta\alpha
+
\mathbf{B}_{g}\Delta V_s,
\label{eq:linearized_model}
\end{equation}

\begin{equation}
\Delta y
=
\mathbf{C}_y\Delta\mathbf{x}.
\end{equation}

The state matrix of the ideal averaged model is

\begin{equation}
\mathbf{A}
=
\begin{bmatrix}
0 &
0 &
-\dfrac{1-\alpha_e}{L_1} &
0 \\[2mm]
0 &
0 &
-\dfrac{1}{L_2} &
-\dfrac{1}{L_2} \\[2mm]
\dfrac{1-\alpha_e}{C_1} &
\dfrac{1}{C_1} &
0 &
0 \\[2mm]
0 &
\dfrac{1}{C_2} &
0 &
-\dfrac{1}{RC_2}
\end{bmatrix}.
\label{eq:state_matrix}
\end{equation}

The duty-cycle input matrix is

\begin{equation}
\mathbf{B}_{\alpha}
=
\begin{bmatrix}
\dfrac{v_{C1e}}{L_1}\\[2mm]
0\\[1mm]
-\dfrac{i_{L1e}}{C_1}\\[2mm]
0
\end{bmatrix},
\label{eq:input_matrix_duty}
\end{equation}

whereas the input-voltage disturbance matrix is

\begin{equation}
\mathbf{B}_{g}
=
\begin{bmatrix}
\dfrac{1}{L_1}\\[2mm]
\dfrac{1}{L_2}\\[2mm]
0\\
0
\end{bmatrix}.
\label{eq:input_matrix_disturbance}
\end{equation}

This formulation distinguishes the manipulated input,
$\Delta\alpha$, from the external input-voltage
disturbance, $\Delta V_s$.

Under zero initial perturbations, the corresponding
input--output relationship is

\begin{equation}
\Delta Y(s)
=
G_{v\alpha}(s)\Delta\alpha(s)
+
G_{vg}(s)\Delta V_s(s),
\label{eq:two_input_model}
\end{equation}

where

\begin{equation}
G_{v\alpha}(s)
=
\mathbf{C}_y
(s\mathbf{I}-\mathbf{A})^{-1}
\mathbf{B}_{\alpha},
\label{eq:duty_transfer}
\end{equation}

and

\begin{equation}
G_{vg}(s)
=
\mathbf{C}_y
(s\mathbf{I}-\mathbf{A})^{-1}
\mathbf{B}_{g}.
\label{eq:disturbance_transfer}
\end{equation}

The distinction between these two channels is particularly
important when investigating disturbance-rejection control,
since changes in the supply voltage cannot generally be
represented as equivalent duty-cycle perturbations without
additional modeling assumptions.

\subsection{Dynamic Characterization of the Landsman Converter}
\label{sec:dynamic_characterization}

\subsubsection{Reported Nominal Transfer Function}

The nominal small-signal representation reported in the
reference converter study
\cite{Patarroyo2026_CukLandsman}
is given by

\begin{equation}
H_{\mathrm{rep}}(s)
=
\frac{
-6.785\times10^{49}s
+
1.781\times10^{54}
}{
\begin{aligned}
&1.04\times10^{34}s^{4}
+
3.61\times10^{38}s^{3}\\
&+
1.84\times10^{44}s^{2}
+
6.25\times10^{47}s\\
&+
9.1\times10^{51}
\end{aligned}
}.
\label{eq:Hvalpha}
\end{equation}

For numerical conditioning and interpretation, the
denominator can be normalized by its leading coefficient,
resulting in

\begin{equation}
H_{\mathrm{rep}}(s)
=
\frac{
-6.52404\times10^{15}s
+
1.71250\times10^{20}
}{
\begin{aligned}
&s^{4}
+
3.47115\times10^{4}s^{3}\\
&+
1.76923\times10^{10}s^{2}\\
&+
6.00962\times10^{13}s
+
8.75000\times10^{17}
\end{aligned}
}.
\label{eq:normalized_transfer}
\end{equation}

The reported transfer function is analyzed independently of the ideal state-space derivation. Its normalized cubic coefficient is $3.47115\times10^4$~s$^{-1}$, close to $1/(RC_2)=3.47222\times10^4$~s$^{-1}$ for the saved parameters, as expected from $-\operatorname{tr}(\mathbf A)$. This corroborates the specified capacitance, but does not by itself prove equality of the analytical and switched models.


\subsubsection{Pole--Zero Analysis}
\label{sec:pole_zero_analysis}

The poles of the reported converter model are obtained
from the roots of the characteristic polynomial in
Equation~\eqref{eq:normalized_transfer}.

The calculated poles correspond to two complex-conjugate
pairs:

\begin{equation}
p_{1,2}
=
-15687.06
\pm
j131497.61,
\end{equation}

and

\begin{equation}
p_{3,4}
=
-1668.71
\pm
j6863.52.
\end{equation}

All poles exhibit negative real parts, indicating
asymptotic stability of the reported nominal open-loop
linear model.

The transmission zero is obtained by solving

\begin{equation}
-6.785\times10^{49}s
+
1.781\times10^{54}
=
0.
\end{equation}

Consequently,

\begin{equation}
z_{\mathrm{RHP}}
=
\frac{1.781\times10^{54}}
{6.785\times10^{49}},
\end{equation}

which yields

\begin{equation}
z_{\mathrm{RHP}}
=
26249.08\ \mathrm{rad/s}.
\label{eq:rhp_zero}
\end{equation}

The positive real part of this zero indicates
non-minimum-phase behavior, introducing limitations
on the achievable closed-loop bandwidth and the
transient response of the voltage-regulation system.

Table~\ref{tab:pole_zero} summarizes the calculated
dynamic characteristics.

\begin{table}[H]
\caption{Pole--zero characterization of the reported
nominal Landsman transfer function.}
\label{tab:pole_zero}

\begin{tabularx}{\textwidth}{lCC}
\toprule

\textbf{Dynamic Element} &
\textbf{Location (rad/s)} &
\textbf{Interpretation} \\

\midrule

$p_1$
& $-15687.06+j131497.61$
& Stable pole \\

$p_2$
& $-15687.06-j131497.61$
& Stable pole \\

$p_3$
& $-1668.71+j6863.52$
& Stable pole \\

$p_4$
& $-1668.71-j6863.52$
& Stable pole \\

$z_{\mathrm{RHP}}$
& $+26249.08$
& Non-minimum-phase zero \\

\bottomrule
\end{tabularx}

\end{table}


\begin{figure}[H]
\centering

\resizebox{0.90\linewidth}{!}{%
\begin{tikzpicture}[
    >=Latex,
    font=\sffamily,
    axisline/.style={
        draw=black!80,
        line width=0.8pt,
        -{Latex[length=2mm]}
    },
    gridline/.style={
        draw=gray!30,
        line width=0.35pt
    },
    polemark/.style={
        draw=methodblue,
        line width=1.5pt
    },
    zeromark/.style={
        draw=red!75!black,
        line width=1.5pt
    }
]

\fill[red!4]
    (0,-3.5) rectangle (3.5,3.5);

\draw[black!45]
    (-3.0,-3.5) rectangle (3.5,3.5);

\foreach \x/\lab in {
    -3/-30,
    -2/-20,
    -1/-10,
    0/0,
    1/10,
    2/20,
    3/30
}{
    \draw[gridline] (\x,-3.5) -- (\x,3.5);
    \node[below,font=\scriptsize]
        at (\x,-3.5) {\lab};
}

\foreach \y/\lab in {
    -3/-150,
    -2/-100,
    -1/-50,
    0/0,
    1/50,
    2/100,
    3/150
}{
    \draw[gridline] (-3,\y) -- (3.5,\y);
    \node[left,font=\scriptsize]
        at (-3,\y) {\lab};
}

\draw[axisline]
    (-3.0,0) -- (3.65,0);

\draw[axisline]
    (0,-3.5) -- (0,3.65);

\node[font=\small]
    at (0.25,-4.0)
    {Real axis ($\times10^3$ rad/s)};

\node[rotate=90,font=\small]
    at (-3.85,0)
    {Imaginary axis ($\times10^3$ rad/s)};

\foreach \x/\y in {
    -1.568706/2.629952,
    -1.568706/-2.629952,
    -0.166871/0.137270,
    -0.166871/-0.137270
}{
    \draw[polemark]
        (\x-0.07,\y-0.07) --
        (\x+0.07,\y+0.07);

    \draw[polemark]
        (\x-0.07,\y+0.07) --
        (\x+0.07,\y-0.07);
}

\draw[zeromark]
    (2.624908,0) circle (0.085);

\draw[
    red!75!black,
    -{Latex[length=1.8mm]},
    line width=0.7pt
]
    (2.10,0.85) -- (2.60,0.13);

\node[
    font=\scriptsize\bfseries,
    text=red!75!black
]
    at (2.05,1.02)
    {RHP zero};

\node[
    font=\scriptsize,
    text=methodblue
]
    at (-1.5,3.25)
    {Left-half plane};

\node[
    font=\scriptsize,
    text=red!70!black
]
    at (1.75,3.25)
    {Right-half plane};

\draw[polemark]
    (-1.75,-4.40) -- (-1.61,-4.26);

\draw[polemark]
    (-1.75,-4.26) -- (-1.61,-4.40);

\node[
    right,
    font=\scriptsize
]
    at (-1.55,-4.33)
    {Poles};

\draw[zeromark]
    (0.75,-4.33) circle (0.07);

\node[
    right,
    font=\scriptsize
]
    at (0.90,-4.33)
    {Transmission zero};

\end{tikzpicture}%
}

\caption{Pole--zero map calculated from the reported nominal
Landsman converter transfer function. The four poles are
located in the left-half plane, whereas the positive real
transmission zero establishes the non-minimum-phase
characteristic of the reported model.}

\label{fig:pole_zero_map}
\end{figure}

The pole--zero distribution in Figure~\ref{fig:pole_zero_map} motivates caution in the selection of controller and observer bandwidths. The switching angular frequency is $2\pi(50,000)\approx3.142\times10^5$~rad/s, while the electrical modal frequencies are $|p_{1,2}|=132430.01$ and $|p_{3,4}|=7063.46$~rad/s. These are calculated from the reported polynomial and are not measured closed-loop bandwidths.

Nevertheless, the existence of a right-half-plane zero
does not establish that a particular ADRC configuration
is stable or superior to conventional PI control.
These properties depend on the implemented controller
and the resulting closed-loop dynamics
\cite{Sun2016NMPADRC,Liu2023NMPADRC}.

\subsubsection{Static Gain and Control Direction}
\label{sec:static_gain}

The local sensitivity of the output voltage to duty-cycle
variations is obtained by differentiating
Equation~\eqref{eq:static_conversion}:

\begin{equation}
\frac{\partial v_{C2e}}
{\partial\alpha_e}
=
-\frac{V_s}{(1-\alpha_e)^2}.
\label{eq:static_gain_signed}
\end{equation}

The magnitude of the static gain is defined as

\begin{equation}
K_{\mathrm{dc}}
=
\left|
\frac{\partial v_{C2e}}
{\partial\alpha_e}
\right|.
\label{eq:static_gain_magnitude}
\end{equation}

For the nominal operating condition,

\begin{equation}
K_{\mathrm{dc}}
=
\frac{36}{(1-0.57143)^2},
\end{equation}

yielding

\begin{equation}
K_{\mathrm{dc}}
\approx
\SI{196}{\volt}.
\label{eq:static_gain_result}
\end{equation}

This result indicates that relatively small variations
in the PWM duty cycle may produce considerable
steady-state output-voltage variations.

The reported transfer function provides a DC gain of

\begin{equation}
H_{\mathrm{rep}}(0)
=
\frac{1.781\times10^{54}}
{9.1\times10^{51}}
=
195.71.
\end{equation}

Although the magnitude is consistent with the static
conversion relationship, the positive sign differs
from the negative duty-cycle-to-output-voltage
sensitivity derived in
Equation~\eqref{eq:static_gain_signed}.

Therefore, the polarity of the internal control
variable must be distinguished from the physical
duty cycle when interpreting the reported
input--output model.



For the positive measurement convention $y_m=-v_{C2}$, direct evaluation of Equation~\eqref{eq:duty_transfer} with $-\mathbf C_y$ and the parameters of Table~\ref{tab:parametros} gives
\begin{equation}
G_{m\alpha}(s)\simeq
\frac{-6.53046\times10^{15}s+1.71499\times10^{20}}
{s^4+3.47222\times10^4s^3+1.77339\times10^{10}s^2+6.02065\times10^{13}s+8.74995\times10^{17}}.
\label{eq:derived_tf}
\end{equation}
Its zero is approximately $2.62614\times10^4$ rad/s and its poles are $-15693.13\pm j131655.60$ and $-1667.98\pm j6855.04$ rad/s. Its static gain is 196 V per unit duty ratio. These values corroborate the non-minimum-phase property and polarity of the reported model, while the small numerical differences are retained rather than treating the transfer functions as identical. At the nominal equilibrium, the ideal source current is $i_{L1e}+i_{L2e}=55.56$ A, giving $V_s(i_{L1e}+i_{L2e})=2000$ W, consistent with Equation~\eqref{eq:output_power}. This ideal balance is not an efficiency estimate for the switched circuit.

\subsection{Active Disturbance Rejection Control Design}
\label{sec:adrc_design}
\subsubsection{Disturbance-Augmented Representation}
For a nominal second-order input--output representation, ADRC groups the unmodeled dynamics and disturbances in a generalized term $f$ \cite{Han2009ADRC,Huang2014ADRC}:
\begin{equation}
\ddot y_m=b_0u+f,\qquad f=g(\mathbf{x},u,t)+(b-b_0)u,
\label{eq:adrc_model}
\end{equation}
where $b_0$ is an effective nominal input coefficient rather than the static gain of the fourth-order converter. Defining $x_1=y_m$, $x_2=\dot y_m$ and $x_3=f$ yields the extended representation $\dot x_1=x_2$, $\dot x_2=x_3+b_0u$, and $\dot x_3=\dot f$. This is a controller-design abstraction, not an exact reduction of the Landsman dynamics. In fact, Equation~\eqref{eq:derived_tf} exhibits relative degree three and an RHP zero. The second-order abstraction consequently treats omitted dynamics as part of the generalized disturbance and does not provide a proof of closed-loop stability.

\subsubsection{Nonlinear Extended State Observer}
The implemented ESO uses three continuous integrators and nonlinear error correction. With $e_o=z_1-y_m$, the block connectivity yields
\begin{align}
\dot z_1&=z_2-\beta_1e_o,\\
\dot z_2&=z_3+b_0u_A-\beta_2\operatorname{fal}(e_o,0.5,\delta_2),\\
\dot z_3&=-\beta_3\operatorname{fal}(e_o,0.25,\delta_1),
\label{eq:eso}
\end{align}
where $u_A$ is the logged plant-input command, including the integral path and injected noise. The initial observer states are zero. The nonlinear correction is defined by
\begin{equation}
\operatorname{fal}(e,a,d)=
\begin{cases}
e/d^{1-a},& |e|\leq d,\\
|e|^a\operatorname{sgn}(e),& |e|>d,
\end{cases}\quad d>0.
\label{eq:fal}
\end{equation}
The separate thresholds $\delta_1$ and $\delta_2$ are both set to one. The use of a linear region near the origin avoids an unbounded local slope. For a linear third-order ESO, the familiar bandwidth parametrization is $\beta_1=3\omega_o$, $\beta_2=3\omega_o^2$ and $\beta_3=\omega_o^3$ \cite{Gao2003Bandwidth}. The actual nonlinear gains here were selected empirically and do not correspond to a verified common observer bandwidth; the linear formula is not used to claim a bandwidth or a stability margin for the implemented system.

\subsubsection{Tracking Differentiator and Nonlinear Feedback}
The discrete TD uses a 1~ms sampling interval $T_d$ and the nonlinear function $\operatorname{fhan}$ provided with the model. Its recurrence is
\begin{align}
v_1[k+1]&=v_1[k]+T_dv_2[k],\\
v_2[k+1]&=v_2[k]+T_d\operatorname{fhan}(v_1[k]-r[k],v_2[k],r_0,h_{TD}),
\label{eq:td}
\end{align}
with $v_1[0]=48$ and $v_2[0]=0$. The initialization corresponds to the fixed measurement reference and is distinct from initialization of the electrical plant. With the constant 48~V reference used in this experiment, the TD states remain at their initialized reference and derivative values. The nonlinear function is implemented as
\begin{align}
d&=h^2r_0,\quad a_0=hq_2,\quad q=q_1+a_0,\\
a_1&=\sqrt{d(d+8|q|)},\\
a_2&=a_0+\operatorname{sgn}(q)(a_1-d)/2,\\
s_q&=[\operatorname{sgn}(q+d)-\operatorname{sgn}(q-d)]/2,\\
a&=(a_0+q-a_2)s_q+a_2,\\
s_a&=[\operatorname{sgn}(a+d)-\operatorname{sgn}(a-d)]/2,\\
\operatorname{fhan}(q_1,q_2,r_0,h)&=-r_0(a/d-\operatorname{sgn}(a))s_a-r_0\operatorname{sgn}(a).
\label{eq:fhan}
\end{align}
For the state errors $e_1=v_1-z_1$ and $e_2=v_2-z_2$, the NLSEF output is
\begin{equation}
u_0=-\operatorname{fhan}(e_1,ce_2,r_0,h_{NLSEF}).
\label{eq:nlsef}
\end{equation}
The TD parameter $h_{TD}$, NLSEF parameter $h_{NLSEF}$, and ESO thresholds are independent. In particular, $h_{NLSEF}$ is a numerical shaping parameter of the nonlinear function, not the simulation integration step.

\subsubsection{Disturbance Compensation and Additional Integral Action}
The compensated signal is formed by subtracting the estimated disturbance from the nonlinear feedback output and scaling the result by $b_0$. A separate continuous integral path accumulates the measured tracking error $e(t)=r(t)-y_m(t)$ with zero initial condition. The complete command is
\begin{align}
\dot\eta&=e(t),\qquad \eta(0)=0,\\
u_A&=\frac{u_0-z_3}{b_0}+K_{i,A}\eta-n(t),
\label{eq:adrc_action}
\end{align}
where $n(t)$ is the common injected control-channel noise. Its negative sign is the sign stored in both command summing blocks. The same command, after the data-type conversion, is returned to the ESO and exported for numerical analysis. Throughout this paper, ADRC denotes this specific nonlinear integral-augmented architecture; it should not be interpreted as a comparison against an unmodified canonical ADRC.

\begin{figure}[H]
\centering
\resizebox{\linewidth}{!}{%
\begin{tikzpicture}[>=Latex,b/.style={draw=methodblue,fill=methodlightblue,rounded corners=1mm,minimum height=9mm,minimum width=17mm,align=center,font=\small},s/.style={draw,circle,minimum size=5mm,inner sep=0pt},ar/.style={-{Latex},thick}]
\node (r) {$r$}; \node[b,right=6mm of r] (td) {TD};
\node[s,right=6mm of td] (err) {$\Sigma$};
\node[b,right=6mm of err] (nl) {NLSEF};
\node[s,right=6mm of nl] (comp) {$\Sigma$};
\node[b,right=5mm of comp] (gain) {$1/b_0$};
\node[s,right=6mm of gain] (sum) {$\Sigma$};
\node[b,right=6mm of sum] (plant) {Landsman\\PWM plant};
\node[right=6mm of plant] (y) {$y_m$};
\node[b,below=16mm of comp] (eso) {Three-state ESO};
\node[b,above=12mm of nl] (int) {$K_{i,A}\int e\,dt$};
\node[above=7mm of sum] (noise) {$n(t)$};
\draw[ar] (r)--(td);\draw[ar] (td)--node[above,font=\scriptsize]{$v_1,v_2$}(err);\draw[ar] (err)--(nl);\draw[ar] (nl)--node[above,font=\scriptsize]{$u_0$}(comp);\draw[ar] (comp)--(gain);\draw[ar] (gain)--(sum);\draw[ar] (sum)--node[above,font=\scriptsize]{$u_A$}(plant);\draw[ar] (plant)--(y);
\draw[ar] (noise)--node[right,font=\scriptsize]{$-$}(sum);\draw[ar] (int.east)-|node[pos=.9,right,font=\scriptsize]{$+$}(sum.north east);
\draw[ar] (eso.north)--node[right,font=\scriptsize]{$-z_3$}(comp.south);\draw[ar] (eso.west)-|node[pos=.82,left,font=\scriptsize]{$-z_1,-z_2$}(err.south);
\draw[ar] (sum.east) ++(2mm,0) coordinate (u) |- (eso.east);
\draw[ar] (y.south) |- ++(0,-27mm) -| (eso.south);
\node[s,left=7mm of int] (etrack) {$\Sigma$};\draw[ar] (r.north) |- (etrack.west);\draw[ar] (etrack)--node[above,font=\scriptsize]{$e$}(int);\draw[ar] (y.north) |- ++(0,23mm) -| node[pos=.92,left,font=\scriptsize]{$-$}(etrack.north);
\end{tikzpicture}}
\caption{Conceptual representation of the implemented nonlinear ADRC with additional integral action. The integral path uses the measured tracking error; the ESO receives the complete plant-input command and voltage feedback. The common noise enters the control command rather than the voltage measurement.}
\label{fig:adrc_architecture}
\end{figure}

\begin{table}[H]
\caption{Numerical parameters of the selected nonlinear ADRC configuration.}
\label{tab:adrc_tuning}
\begin{tabularx}{\textwidth}{lCX}
\toprule
Parameter & Value & Role\\
\midrule
$b_0$ & 30 & Nominal input coefficient used in ESO and compensation\\
$\beta_1,\beta_2,\beta_3$ & 90, 35, 4 & Nonlinear observer gains\\
$\delta_1,\delta_2$ & 1, 1 & Thresholds of nonlinear error correction\\
$r_0$ & 60 & Nonlinear-function parameter\\
$c$ & 0.998985 & State-error scaling\\
$T_d$ & 1 ms & TD sampling and update increment\\
$h_{TD}$ & 0.005 & TD shaping parameter\\
$h_{NLSEF}$ & 5 & NLSEF shaping parameter\\
$v_1[0],v_2[0]$ & 48, 0 & TD initial states\\
$K_{i,A}$ & 1.7 & Additional integral gain, selected from the explored values\\
\bottomrule
\end{tabularx}
\end{table}

\subsection{Reference Proportional--Integral Controller}
\label{sec:pi_design}
The reference PI controller is a continuous parallel PID block with the derivative gain set to zero. Its plant-input command is
\begin{equation}
u_P=K_pe(t)+K_i\int_0^te(\tau)\,d\tau-n(t),\qquad
K_p=1.47\times10^{-4},\quad K_i=1.03.
\label{eq:pi_control_law}
\end{equation}
The error in this expression is calculated using the PI branch voltage. The integrator is initialized at zero. The PI gains are retained from the previous implementation \cite{Patarroyo2026_CukLandsman} throughout the exploration. Neither the PI block's explicit output saturation nor its anti-windup option is enabled. The present comparison does not constitute equivalent multi-objective optimization of both controllers. The signed commands $u_P$ and $u_A$ are logged at the inputs of the corresponding switched converter subsystems, but are not identified with an independently measured physical PWM duty ratio. No claim concerning switching losses, device stress or conversion efficiency follows from their sampled variation alone.

\subsection{Simulation Configuration and Comparative Protocol}
\label{sec:simulation_setup}
The switched model \texttt{LANDSMAN\_simulink.slx} contains two nominally identical converter subsystems, with MOSFETs, diodes, passive components and PWM generators operating at 50~kHz. Each controller regulates its own simulated output-voltage channel. A positive measurement reference of 48~V is used in both branches; it corresponds to the nominal negative physical output-voltage convention of the ideal model. The model uses continuous Specialized Power Systems simulation with the variable-step solver \texttt{ode23t}. The maximum integration step is 1~$\mu$s (5\% of the nominal 20~$\mu$s switching period), and the exported signals use a 1~$\mu$s sampling interval. The integration step is not assumed to be fixed. The simulation horizon is 100~ms.

Both supply Step blocks specify a transition from 36 to 28~V at the nominal time $t_p=0.05$~s. The input reduction is $8/36=22.22\%$. The ideal equilibrium duty ratio increases from 0.57143 to 0.63158, showing that the regulation task changes the nominal operating point. The supply step time is obtained from the saved block configuration rather than from a separately logged source-voltage trajectory. A separate output-path step is scheduled at 0.16~s and is inactive throughout the evaluated horizon.

A single Band-Limited White Noise block is connected to the negative input of both command summing junctions. Its noise power parameter is $4\times10^{-7}$, correlation sample time 1~ms and seed 23341. Under the block's power-to-discrete-variance convention, the nominal standard deviation is $\sqrt{4\times10^{-7}/10^{-3}}=0.02$ in command units. This is a control-input disturbance, not independently added voltage measurement noise. Sharing one source ensures identical injected samples for the paired runs; it does not provide statistical evidence across multiple realizations.

\begin{table}[H]
\caption{Switched simulation configuration and evaluation protocol.}
\label{tab:simulation_conditions}
\begin{tabularx}{\textwidth}{lX}
\toprule
Parameter & Setting\\
\midrule
Software & MATLAB/Simulink R2023b, Update 3\\
Simulation horizon & 0--100 ms\\
Solver & Variable-step \texttt{ode23t}\\
Maximum solver step & 1 $\mu$s\\
Relative / absolute tolerance & $10^{-5}$ / automatic\\
Export interval / samples & 1 $\mu$s / 100,001 per signal\\
PWM frequency & 50 kHz\\
Reference & 48 V (positive measurement channel)\\
Nominal input step & 36 to 28 V at 50 ms\\
Noise source & One shared control-channel noise block\\
Noise power / sample time / seed & $4\times10^{-7}$ / 1 ms / 23341\\
Gain exploration & $K_{i,A}\in\{1.0,1.1,1.2,1.3,1.7\}$\\
PI benchmark & Fixed gains; no matched re-optimization\\
\bottomrule
\end{tabularx}
\end{table}

\subsubsection{Exploratory Gain Selection and Data Traceability}
Following structural correction of the ADRC loop, the additional integral gain was varied while the observer and nonlinear-feedback parameters were retained. Five saved simulations provide the evaluated values $K_{i,A}=1.0$, 1.1, 1.2, 1.3 and 1.7; the first configuration has an unscaled integral path. This is a sequential exploratory sweep, not a predefined exhaustive optimization. The selected gain is the highest of the investigated values and produces the lowest four full-horizon tracking-error indices among these runs. The corresponding command variation remains below the fixed PI benchmark. Because the selection and comparison use the same disturbance scenario, the final results are in-sample and should not be presented as a held-out validation.

For the selected run, 12 exported channels comprise the two voltage trajectories, two command trajectories and eight accumulated-error trajectories. Each contains 100,001 finite samples from 0 to 0.1~s on matching, strictly increasing time grids. The final model, workspace, block parameters and configuration were exported with the trajectories. Independent post-processing uses the original voltage and command samples without smoothing, interpolation or decimation. These files document the configuration associated with the selected simulation.

\subsection{Performance Evaluation Metrics}
\label{sec:performance_metrics}
The error for each controller is $e(t)=48-y_m(t)$, using the simulated voltage measurement with its original sign. Over the interval $[0,T]$, with $T=0.1$~s, the four accumulated criteria are
\begin{align}
\IAE(T)&=\int_0^T|e(t)|\,dt,\\
\ISE(T)&=\int_0^T e^2(t)\,dt,\\
\ITAE(T)&=\int_0^T t|e(t)|\,dt,\\
\ITSE(T)&=\int_0^T te^2(t)\,dt.
\label{eq:indices}
\end{align}
The trapezoidal rule is applied on the exported timestamps to the integrands in Equation~\eqref{eq:indices}. For the post-disturbance interval $[t_p,T]$, IAE and ISE are evaluated with the same integrands and restricted integration bounds. The post-disturbance RMSE is
\begin{equation}
\mathrm{RMSE}_{p}=\sqrt{\frac{1}{T-t_p}\int_{t_p}^{T}e^2(t)\,dt}.
\label{eq:rmse}
\end{equation}
It measures the average squared-error magnitude over that interval, rather than only the final steady-state behavior. The sampled total variation of the logged command is
\begin{equation}
\mathrm{TV}(u)=\sum_{k=1}^{N-1}|u[k]-u[k-1]|,
\label{eq:tv}
\end{equation}
with the same definition applied to the samples within $[t_p,T]$. This quantity is sampling-dependent; comparisons therefore use the common export interval. It describes command variation and not energy expenditure or switching loss.
For each positive metric $M$, the relative reduction achieved by ADRC with respect to PI is
\begin{equation}
\Delta_M=100\left(1-\frac{M_A}{M_P}\right)\%.
\label{eq:improvement}
\end{equation}
A positive value indicates a smaller metric under ADRC. The exported accumulated-error channels include a negative reporting gain; their magnitudes are used solely to cross-check the independently integrated positive criteria. All reported values below are obtained from the independent calculations.

\section{Results}
\label{sec:results}
\subsection{Influence of the Additional Integral Gain}
Table~\ref{tab:gain_sweep} reports the exploratory gain sequence. Increasing $K_{i,A}$ from 1.0 to 1.7 reduces all four full-horizon ADRC error indices in the evaluated scenario. Over the same sequence, the total variation of the ADRC command increases from 3.094831 to 3.259742, indicating a trade-off between more aggressive integral correction and command smoothness. The selected gain of 1.7 produces the lowest observed errors while retaining a lower sampled command variation than PI. It is not claimed to be an optimum beyond the evaluated values. The PI results remain essentially unchanged across the sequence.
\begin{table}[H]
\caption{Exploratory integral-gain sweep for the corrected ADRC implementation. The same nominal disturbance scenario was used for each gain.}
\label{tab:gain_sweep}
\begin{tabularx}{\textwidth}{CCCCCC}
\toprule
$K_{i,A}$ & IAE & ISE & ITAE & ITSE & TV\\
\midrule
1.0 & 0.865135 & 18.696399 & 0.021324 & 0.201890 & 3.094831 \\
1.1 & 0.801411 & 16.943391 & 0.019745 & 0.173867 & 3.118770 \\
1.2 & 0.748961 & 15.504665 & 0.018542 & 0.152990 & 3.141153 \\
1.3 & 0.704806 & 14.302516 & 0.017594 & 0.137016 & 3.162949 \\
1.7 & 0.580699 & 10.977922 & 0.015207 & 0.099786 & 3.259742 \\
\bottomrule
\end{tabularx}
\end{table}
The decreasing tracking-error indices demonstrate a sensitivity to the additional integral path. In particular, the change from 1.0 to 1.7 reduces the ADRC ISE by 41.28\% relative to its own initial corrected configuration. This result does not identify how much of the improvement is attributable to disturbance estimation alone; a separate integral-only ablation would be required for that purpose.

\subsection{Output-Voltage Regulation}
Figure~\ref{fig:voltage_response} presents the complete simulated voltage trajectories for both controllers with the selected ADRC gain. The startup transient and the nominal input-voltage step are included in the same 100~ms record. The reference is 48~V, and the dotted vertical line denotes the nominal supply-voltage change. The lower cumulative errors reported in Section~\ref{sec:integral_results} indicate a reduction in overall tracking deviations under the selected ADRC configuration. The time histories retain the transient and oscillatory behavior rather than replacing it with a smoothed envelope.
\begin{figure}[H]
\centering
\includegraphics[width=\linewidth]{figures/F01_output_voltage.pdf}
\caption{Simulated output-voltage measurement under PI and ADRC with additional integral action. The reference is 48 V, and the nominal supply voltage decreases from 36 to 28 V at $t=50$ ms (vertical dotted line). Both control commands receive the same injected noise realization.}
\label{fig:voltage_response}
\end{figure}

\subsection{Input-Voltage Disturbance Rejection}
Figure~\ref{fig:disturbance_response} enlarges the time interval around the input-voltage step and the subsequent recovery. Restricting the integration to the post-step interval prevents the startup improvement from being interpreted as the entire disturbance-rejection benefit. Table~\ref{tab:post_metrics} shows the corresponding reductions in tracking errors. The post-step IAE decreases from 0.169981 to 0.149197 V s and the ISE decreases from 0.890758 to 0.736034 V$^2$ s. The post-step RMSE decreases by 9.10\%. These results support improved rejection of the particular supply-voltage disturbance tested, in the presence of the common injected noise.
\begin{figure}[H]
\centering
\includegraphics[width=\linewidth]{figures/F02_disturbance_response.pdf}
\caption{Enlarged view of the simulated voltage responses around and after the nominal 36-to-28 V input-voltage step at $t=50$ ms. The dash-dotted horizontal line denotes the 48 V reference.}
\label{fig:disturbance_response}
\end{figure}
\begin{table}[H]
\caption{Performance after the nominal input-voltage disturbance, evaluated over 50--100 ms.}
\label{tab:post_metrics}
\begin{tabularx}{\textwidth}{lCCC}
\toprule
Metric & PI & ADRC & Reduction\\
\midrule
TV, post-step & 1.614096 & 1.590236 & 1.48\% \\
IAE, post-step (V s) & 0.169981 & 0.149197 & 12.23\% \\
ISE, post-step (V$^2$ s) & 0.890758 & 0.736034 & 17.37\% \\
RMSE, post-step (V) & 4.220801 & 3.836755 & 9.10\% \\
\bottomrule
\end{tabularx}
\end{table}

\subsection{Control-Action Characteristics}
Figure~\ref{fig:control_signals} shows the signed plant-input commands. Both include the same realization of the injected noise. The command variation over the full record is 3.361899 with PI and 3.259742 with ADRC, a reduction of 3.04\%. In the post-step interval the reduction is 1.48\%. Thus the substantial reductions in voltage-tracking errors are obtained without an increase in the sampled command variation for this comparison. The difference in variation is considerably smaller than the improvements in the squared-error indices. As the physical PWM duty-cycle mapping and saturation behavior have not been independently characterized, these data should not be interpreted as evidence of reduced switching stress or improved power-conversion efficiency.
\begin{figure}[H]
\centering
\includegraphics[width=\linewidth]{figures/F03_control_signals.pdf}
\caption{Signed control signals supplied to the simulated Landsman converter subsystems under PI and ADRC with additional integral action. The dotted line indicates the nominal input-voltage step at 50 ms. The signals include the same injected noise realization.}
\label{fig:control_signals}
\end{figure}

\subsection{Integral Tracking-Error Assessment}
\label{sec:integral_results}
The cumulative trajectories of the four integral criteria are shown in Figure~\ref{fig:integral_indices}. Since their integrands are nonnegative, all independently calculated cumulative trajectories are nondecreasing. The final magnitudes agree with the sign-corrected Simulink exports within 0.001\% relative discrepancy, providing a numerical consistency check between the trajectory-based and model-based calculations.
\begin{figure}[H]
\centering
\includegraphics[width=\linewidth]{figures/F04_cumulative_error_indices.pdf}
\caption{Cumulative tracking-error indices for PI and ADRC: (a) IAE; (b) ISE; (c) ITAE; and (d) ITSE. The indices are evaluated from the beginning of the simulation using the simulated voltage measurement and the 48 V reference. Dotted vertical lines indicate the nominal input-voltage step at 50 ms.}
\label{fig:integral_indices}
\end{figure}
\begin{table}[H]
\caption{Full-record performance comparison over 0--100 ms with the selected ADRC gain $K_{i,A}=1.7$. Positive reductions indicate smaller values with ADRC.}
\label{tab:full_metrics}
\begin{tabularx}{\textwidth}{lCCC}
\toprule
Metric & PI & ADRC & Reduction\\
\midrule
IAE (V s) & 0.794416 & 0.580699 & 26.90\% \\
ISE (V$^2$ s) & 18.656432 & 10.977922 & 41.16\% \\
ITAE (V s$^2$) & 0.018652 & 0.015207 & 18.47\% \\
ITSE (V$^2$ s$^2$) & 0.170399 & 0.099786 & 41.44\% \\
TV & 3.361899 & 3.259742 & 3.04\% \\
\bottomrule
\end{tabularx}
\end{table}
Table~\ref{tab:full_metrics} reports the final values. ADRC reduces IAE by 26.90\% and ISE by 41.16\%. The time-weighted indices also decrease: ITAE by 18.47\% and ITSE by 41.44\%. The larger percentage improvements in squared-error criteria are consistent with reductions in the contribution of relatively large tracking deviations. These quantities are related measures calculated from the same two trajectories, not independent trials or independent statistical tests.

\subsection{Normalized Performance Comparison}
Figure~\ref{fig:normalized_performance} expresses the selected metrics relative to the corresponding PI baseline of 100\%. All nine plotted metrics are below this reference for the selected gain. The strongest improvements occur in ISE and ITSE, whereas the improvement in command variation is modest. The full-horizon and post-step indices also illustrate that a substantial part of the overall benefit is associated with the startup interval, while a measurable benefit remains during the disturbance-recovery interval.
\begin{figure}[H]
\centering
\includegraphics[width=\linewidth]{figures/F05_normalized_performance.pdf}
\caption{Selected performance indices normalized to the corresponding PI baseline (100\%). TV denotes sampled total variation of the logged control signal. Post-step metrics are evaluated over 50--100 ms. Values below 100\% denote smaller values under ADRC for the investigated configuration.}
\label{fig:normalized_performance}
\end{figure}

\section{Discussion}
\label{sec:discussion}
\subsection{Interpretation of the Comparative Results}
The nominal analytical model identifies a stable open-loop linearization with an RHP zero. Its NMP character constrains achievable feedback performance independently of the controller architecture. The nonlinear ADRC with additional integral action nevertheless achieves smaller accumulated voltage errors than the fixed PI benchmark under the evaluated common disturbance conditions. The post-step indices confirm that the improvement is not limited to startup. These observations are consistent with the objective of disturbance-oriented control, but they do not demonstrate cancellation of the RHP zero or closed-loop stability across the operating envelope.

The gain sweep is particularly informative because the earlier corrected ADRC configuration with an unscaled integral path does not outperform PI on all error indices. The subsequent improvement occurs as the additional integral gain is increased while the observer and nonlinear-feedback settings are retained. Consequently, the evidence supports the performance of the complete integral-augmented architecture, rather than attributing the entire improvement to the ESO. A PI re-optimization and a matched integral-only ablation would be necessary to isolate the observer contribution and compare controller classes under the same tuning budget.

The reduction in full-record command TV is modest compared with the error reductions, and TV increases along the explored ADRC gain sequence. This reinforces the importance of selecting controller parameters using both voltage-tracking and command-variation criteria. The result is a configuration-specific trade-off, rather than an assertion that more aggressive integral action invariably improves regulation.

\subsection{Relationship to Previous Research and Engineering Implications}
Previous investigations of ADRC for Boost and SEPIC converters have highlighted the role of plant information, bandwidth selection and sensitivity requirements in NMP systems \cite{Ahmad2019BoostADRC,Kumar2024SEPICADRC}. The present study extends this line of investigation to the considered Landsman configuration by connecting its nominal analytical dynamics to a documented nonlinear implementation and an independently recomputed paired simulation. The additional integral path is explicit in the control equations, distinguishing the tested architecture from a purely canonical ADRC formulation.

The common control-channel noise source removes a confounding factor that would otherwise arise if separate random sequences were injected into the compared branches. It also makes the final paired comparison repeatable for the stored seed. However, the common realization does not demonstrate robustness to arbitrary noise amplitudes, spectra or measurement noise. Future controller assessments should distinguish supply-voltage disturbances, load changes, control-input perturbations and sensor noise, since their physical injection points and closed-loop effects differ.

\subsection{Limitations and Future Research}
The evidence is limited to switched-circuit simulations at a nominal load and a single input-voltage step, one noise realization and a finite 100~ms horizon. The gain sweep and selected comparison use the same scenario, while the PI gains are fixed. Accordingly, the reported reductions are exploratory and do not establish statistical superiority, optimal controller tuning, asymptotic stability or generalized robustness. The present integral-error and TV metrics summarize the specified observation intervals; they do not demonstrate superiority in steady-state regulation or bound the worst-case response. The voltage trajectories retain residual deviations, so the lower accumulated indices must not be equated with exact steady-state tracking.

Further work should include a matched tuning objective for both controllers, a comparison against the integral-only branch, multiple independent noise seeds and amplitudes, load and reference disturbances, parameter variations, longer observation horizons, and solver-convergence tests. Explicit actuator constraints and anti-windup behavior should also be evaluated using the physical PWM duty ratio. The analytical operating-point results require experimental or hardware-in-the-loop verification before extrapolation to a physical 2~kW converter.

\section{Conclusions}
\label{sec:conclusions}
This work presented an analytical and switched-simulation assessment of a nonlinear integral-augmented ADRC for a nominal 2~kW Landsman DC--DC converter. The averaged model establishes the nominal equilibrium, a positive measurement-channel static gain of approximately 196 V per unit duty ratio, and an RHP zero near $2.63\times10^4$ rad/s. The corrected controller implementation incorporates a three-state nonlinear ESO, a discrete TD, NLSEF and a separate integral tracking-error path.

For the explored gain sequence, $K_{i,A}=1.7$ produces the lowest four accumulated voltage-error indices. Relative to the fixed PI benchmark under the same nominal 36-to-28 V supply step and shared control-channel noise, the selected ADRC reduces IAE, ISE, ITAE and ITSE by 26.90\%, 41.16\%, 18.47\% and 41.44\%, respectively. Post-disturbance IAE and ISE decrease by 12.23\% and 17.37\%, and the sampled command TV decreases by 3.04\% over the complete record. The results establish a favorable configuration-specific accuracy--variation trade-off in the simulated scenario. They do not establish general robustness or the superiority of ADRC over an equivalently optimized PI controller. The documented model and numerical reproduction procedure provide a basis for subsequent independent validation.

% Author contributions, funding, acknowledgments and conflicts must be confirmed by the authors before submission.
% \authorcontributions{To be confirmed.}
% \funding{To be confirmed.}
% \conflictsofinterest{To be confirmed.}
\dataavailability{The simulation model, saved configuration, exported voltage and control trajectories, and post-processing code are available in the local reproducibility materials associated with this study. Public repository deposition and the permanent access identifier remain to be finalized by the authors.}
\abbreviations{Abbreviations}{%
The following abbreviations are used in this manuscript:\\

\noindent
\begin{tabular}{@{}ll}

ADRC
& Active Disturbance Rejection Control\\

CCM
& Continuous Conduction Mode\\

DC
& Direct Current\\

DC--DC
& Direct Current to Direct Current\\

ESO
& Extended State Observer\\

IAE
& Integral Absolute Error\\

ISE
& Integral Squared Error\\

ITAE
& Integral of Time-weighted Absolute Error\\

ITSE
& Integral of Time-weighted Squared Error\\

NMP
& Non-Minimum Phase\\

NLSEF
& Nonlinear State Error Feedback\\

PI
& Proportional--Integral\\

PID
& Proportional--Integral--Derivative\\

PWM
& Pulse-Width Modulation\\

RHP
& Right-Half Plane\\

RMSE
& Root Mean Square Error\\

SEPIC
& Single-Ended Primary-Inductor Converter\\

TD
& Tracking Differentiator\\

TV
& Total Variation\\

\end{tabular}
}


\begin{adjustwidth}{-\extralength}{0cm}

\reftitle{References}

\bibliography{refs}


\PublishersNote{}

\end{adjustwidth}


\end{document}
