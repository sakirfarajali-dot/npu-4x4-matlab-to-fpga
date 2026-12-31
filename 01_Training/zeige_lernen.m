function zeige_lernen(W1, W2, Xtest, Ttest, schritt)
% Zeigt in einem Fenster, wie das Netz lernt: Testbilder, Gewichte und Genauigkeit.

    persistent fenster bild texte linie
    b = sqrt(size(W1, 1)) + 2;                      % Breite einer Kachel: Bild und 2 Punkte Abstand

    % Was kann das Netz gerade?
    [~, platz]  = max(max(Xtest * W1, 0) * W2, [], 2);
    erkannt     = platz - 1;
    genauigkeit = 100 * mean(erkannt == Ttest);

    if schritt == 0                                 % beim ersten Mal: Fenster aufbauen
        fenster = figure('Name', 'So lernt das Netz', 'WindowStyle', 'normal', ...
                         'Position', [80 200 1300 450]);
        colormap(gray)

        subplot(1, 3, 1)
        imagesc(kacheln(Xtest(1:16, :).'))
        axis image off
        title('16 Testbilder: grün = richtig erkannt')
        for n = 1:16
            texte(n) = text(b*mod(n-1, 4) + 2, b*floor((n-1)/4) + 4, '0', ...
                            'FontSize', 14, 'FontWeight', 'bold', 'BackgroundColor', 'k', 'Margin', 1);
        end

        subplot(1, 3, 2)
        bild = imagesc(kacheln(W1(:, 1:16)));
        axis image off
        title('Gewichte von Neuron 1 bis 16')

        subplot(1, 3, 3)
        linie = semilogx(1, genauigkeit, 'o-', 'LineWidth', 2, 'MarkerSize', 3);
        axis([1 6000 0 100])
        set(gca, 'XTick', [1 10 100 1000 6000])
        grid on
        xlabel('Lernschritte')
        ylabel('Testbilder richtig in %')
    end

    if ~ishandle(fenster)                           % Fenster geschlossen: nichts mehr zeigen
        return
    end

    % Danach nur noch die Inhalte austauschen
    farben = [0.9 0 0; 0 0.7 0];                    % rot = falsch, grün = richtig
    for n = 1:16
        ok = erkannt(n) == Ttest(n);
        set(texte(n), 'String', num2str(erkannt(n)), 'Color', farben(ok + 1, :))
    end
    set(bild, 'CData', kacheln(W1(:, 1:16)))
    set(linie, 'XData', [get(linie, 'XData') max(schritt, 1)], 'YData', [get(linie, 'YData') genauigkeit])
    title(get(linie, 'Parent'), sprintf('Schritt %d: %.2f %% richtig', schritt, genauigkeit))
    drawnow
end


function B = kacheln(M)
% Legt die 16 Spalten von M als 4 x 4 kleine Bilder nebeneinander.

    s = sqrt(size(M, 1));                           % Seitenlänge: 20 bei 20 x 20 Bildpunkten
    B = ones(4*s + 6, 4*s + 6);
    for n = 1:16
        b = reshape(M(:, n), s, s).';
        b = (b - min(b(:))) / (max(b(:)) - min(b(:)));      % jedes Bild von schwarz bis weiß
        zeile  = (s + 2) * floor((n-1)/4);
        spalte = (s + 2) * mod(n-1, 4);
        B(zeile + (1:s), spalte + (1:s)) = b;
    end
end
