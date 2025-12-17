classdef DCMachine_NoVisual_App < matlab.apps.AppBase

    %% UI COMPONENTS
    properties (Access = public)
        UIFigure matlab.ui.Figure

        IfSlider matlab.ui.control.Slider
        IfSliderLabel matlab.ui.control.Label
        CalculateButton matlab.ui.control.Button

        UITable matlab.ui.control.Table
        UIAxes matlab.ui.control.UIAxes
        Marker matlab.graphics.chart.primitive.Line

        ParamPanel matlab.ui.container.Panel
        RaField matlab.ui.control.NumericEditField
        RLField matlab.ui.control.NumericEditField
        NField  matlab.ui.control.NumericEditField

        ResultsPanel matlab.ui.container.Panel
        KaPhiLabel matlab.ui.control.Label
        EaLabel matlab.ui.control.Label
        IaLabel matlab.ui.control.Label
        TorqueLabel matlab.ui.control.Label
        PowerLabel matlab.ui.control.Label
    end

    %% INITIAL VALUES
    properties (Access = private)
        Ra = 0.2;
        RL = 2;
        N  = 1200;

        If_table = [0 0.1 0.2 0.3 0.4 0.5 0.6 0.8 1.0 1.2];
        Ea_table = [5 20 40 60 79 93 102 114 120 125];
    end

    %% STARTUP
    methods (Access = private)

        function startupFcn(app)

            app.UITable.Data = table(app.If_table', app.Ea_table', ...
                'VariableNames', {'If (A)', 'Ea (V)'});

            plot(app.UIAxes, app.If_table, app.Ea_table, ...
                'LineWidth', 3, 'Color',[0 0.45 0.74]);
            hold(app.UIAxes, 'on');

            app.Marker = plot(app.UIAxes, app.IfSlider.Value, ...
                interp1(app.If_table, app.Ea_table, app.IfSlider.Value), ...
                'o','MarkerSize',9,...
                'MarkerFaceColor',[0.85 0.1 0.1],...
                'MarkerEdgeColor','none');

            title(app.UIAxes,'Magnetization Curve (Ea vs If)',...
                'FontWeight','bold','Color',[0 0.25 0.45]);
            xlabel(app.UIAxes,'Field Current If (A)');
            ylabel(app.UIAxes,'Generated EMF Ea (V)');
            grid(app.UIAxes,'on');

            app.KaPhiLabel.Text  = "";
            app.EaLabel.Text     = "";
            app.IaLabel.Text     = "";
            app.TorqueLabel.Text = "";
            app.PowerLabel.Text  = "";
        end
    end

    %% CALCULATION
    methods (Access = private)

        function calculate(app)

            app.Ra = app.RaField.Value;
            app.RL = app.RLField.Value;
            app.N  = app.NField.Value;

            If = app.IfSlider.Value;
            Ea = interp1(app.If_table, app.Ea_table, If);

            omega = 2*pi*app.N/60;
            KaPhi = Ea / omega;
            Ia = Ea / (app.Ra + app.RL);
            T  = KaPhi * Ia;
            PL = Ia^2 * app.RL;

            app.KaPhiLabel.Text  = sprintf("KaΦ = %.3f V·s/rad", KaPhi);
            app.EaLabel.Text     = sprintf("Ea  = %.1f V", Ea);
            app.IaLabel.Text     = sprintf("Ia  = %.2f A", Ia);
            app.TorqueLabel.Text = sprintf("T   = %.2f N·m", T);
            app.PowerLabel.Text  = sprintf("PL  = %.1f W", PL);

            app.Marker.XData = If;
            app.Marker.YData = Ea;
        end
    end

    %% UI CREATION
    methods (Access = private)

        function createComponents(app)

            % MAIN WINDOW
            app.UIFigure = uifigure('Position',[100 100 1100 700],...
                'Color',[0.94 0.95 0.97]);
            app.UIFigure.Name = 'DC Generator Analysis';

            % TITLE
            uilabel(app.UIFigure,...
                'Text','Interactive Steady-State Analysis of a Separately Excited DC Generator',...
                'FontSize',20,...
                'FontWeight','bold',...
                'FontColor',[0 0.25 0.45],...
                'HorizontalAlignment','center',...
                'Position',[100 650 900 35]);

            % SLIDER
            app.IfSliderLabel = uilabel(app.UIFigure,...
                'Text','Field Current If (A)',...
                'FontWeight','bold',...
                'Position',[40 600 300 22]);

            app.IfSlider = uislider(app.UIFigure,...
                'Position',[40 580 420 3],...
                'Limits',[0 1.2],...
                'Value',0.8);

            % TABLE
            app.UITable = uitable(app.UIFigure,...
                'Position',[40 300 420 240],...
                'FontSize',12,...
                'BackgroundColor',[1 1 1;0.96 0.97 0.99],...
                'RowName',[]);

            % PARAMETERS PANEL
            app.ParamPanel = uipanel(app.UIFigure,...
                'Title','Machine Parameters',...
                'FontWeight','bold',...
                'BackgroundColor',[1 1 1],...
                'Position',[40 160 420 120]);

            uilabel(app.ParamPanel,'Text','Ra (Ω)','Position',[20 60 60 22]);
            app.RaField = uieditfield(app.ParamPanel,'numeric','Position',[80 60 80 22],'Value',app.Ra);

            uilabel(app.ParamPanel,'Text','RL (Ω)','Position',[180 60 60 22]);
            app.RLField = uieditfield(app.ParamPanel,'numeric','Position',[240 60 80 22],'Value',app.RL);

            uilabel(app.ParamPanel,'Text','N (rpm)','Position',[20 20 60 22]);
            app.NField = uieditfield(app.ParamPanel,'numeric','Position',[80 20 80 22],'Value',app.N);

            % CALCULATE BUTTON
            app.CalculateButton = uibutton(app.UIFigure,'push',...
                'Text','CALCULATE',...
                'FontSize',13,...
                'FontWeight','bold',...
                'BackgroundColor',[0 0.45 0.74],...
                'FontColor','white',...
                'Position',[40 120 420 34],...
                'ButtonPushedFcn',@(btn,event) calculate(app));

            % PLOT
            app.UIAxes = uiaxes(app.UIFigure,...
                'Position',[520 340 540 260],...
                'BackgroundColor',[1 1 1]);

            % RESULTS PANEL
            app.ResultsPanel = uipanel(app.UIFigure,...
                'Title','Calculated Results',...
                'FontWeight','bold',...
                'BackgroundColor',[1 1 1],...
                'Position',[600 120 360 200]);

            labelWidth = 300;
            x = (360-labelWidth)/2;

            app.KaPhiLabel  = uilabel(app.ResultsPanel,'Text','',...
                'FontSize',12,'Position',[x 140 labelWidth 22],'HorizontalAlignment','center');
            app.EaLabel     = uilabel(app.ResultsPanel,'Text','',...
                'FontSize',12,'Position',[x 110 labelWidth 22],'HorizontalAlignment','center');
            app.IaLabel     = uilabel(app.ResultsPanel,'Text','',...
                'FontSize',12,'Position',[x 80 labelWidth 22],'HorizontalAlignment','center');
            app.TorqueLabel = uilabel(app.ResultsPanel,'Text','',...
                'FontSize',12,'Position',[x 50 labelWidth 22],'HorizontalAlignment','center');
            app.PowerLabel  = uilabel(app.ResultsPanel,'Text','',...
                'FontSize',12,'Position',[x 20 labelWidth 22],'HorizontalAlignment','center');
        end
    end

    %% CONSTRUCTOR
    methods (Access = public)
        function app = DCMachine_NoVisual_App
            createComponents(app);
            startupFcn(app);
        end
    end
end