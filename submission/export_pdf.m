function export_pdf(fig, outfile)
%EXPORT_PDF  Save a figure as a vector PDF whose fonts are all subset-embedded.
%   export_pdf(gcf, 'figures/fig-name.pdf')
%   Use it in place of exportgraphics(gcf, file, 'ContentType', 'vector').
%   The PDF written by exportgraphics is rewritten by Ghostscript, so that the
%   submission site (PaperPlaza / PaperCept) does not modify its fonts.
%   Tested with MATLAB R2025b on macOS; adjust the path of gs on other systems.
    ax = findall(fig, 'Type', 'axes');
    for k = 1:numel(ax)
        try, ax(k).Toolbar.Visible = 'off'; catch, end   % keep the axes toolbar out of the file
    end
    tmp = [tempname '.pdf'];
    exportgraphics(fig, tmp, 'ContentType', 'vector');
    gs = '/usr/local/bin/gs';
    cmd = sprintf(['env -u DYLD_LIBRARY_PATH "%s" -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite ' ...
        '-dCompatibilityLevel=1.4 -dPDFSETTINGS=/prepress -dEmbedAllFonts=true -dSubsetFonts=true ' ...
        '-dAutoRotatePages=/None -dDownsampleColorImages=false -dDownsampleGrayImages=false ' ...
        '-dDownsampleMonoImages=false -sOutputFile="%s" "%s"'], gs, outfile, tmp);
    [status, msg] = system(cmd);
    if status ~= 0
        copyfile(tmp, outfile);
        warning('export_pdf:gs', 'Ghostscript failed (%s). The unprocessed PDF was saved instead.', strtrim(msg));
    end
    delete(tmp);
end
