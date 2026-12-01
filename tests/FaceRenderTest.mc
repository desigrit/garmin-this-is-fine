import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;
import Toybox.WatchUi;

(:test)
function renderClockAndWakeFrames(logger as Test.Logger) as Boolean {
    // Use the target's real resource loader. The compiler accepts compressed
    // status icons that this device rejects on the very first clock draw.
    // Cover the clock and indicators using the native palette. A second full
    // framebuffer would take memory that the watch normally gives to the face.
    var bitmap = new Graphics.BufferedBitmap({ :width => 208, :height => 70 });
    var dc = bitmap.getDc();
    var scene = new FineScene();
    var data = new FaceData();
    data.charge = 10;
    data.jerseyDay = "30";
    data.jerseyMonth = "Nov";

    for (var theme = 0; theme < 2; theme += 1) {
        data.night = (theme == 1);
        data.clock = data.night ? "22:03" : "1:09";
        data.weather = data.night ? "-40°" : "12°";
        data.alarm = true;
        data.phone = true;
        scene.draw(dc, data, 0, FaceRules.CLOCK);

        data.alarm = false;
        data.phone = false;
        data.weather = "--°";
        scene.draw(dc, data, 0, FaceRules.CLOCK);
        for (var pose = 0; pose < 4; pose += 1) {
            scene.draw(dc, data, pose, FaceRules.FINE);
            scene.draw(dc, data, pose, FaceRules.COFFEE);
        }
        scene.rest();
        scene.draw(dc, data, 0, FaceRules.CLOCK);
    }
    scene.release();
    return true;
}

(:test)
function jerseyFitsNativeDisplay(logger as Test.Logger) as Boolean {
    // The room tiles have up to 16 colors. At four bits per pixel this
    // reaches the printed chest using about the same memory as the clock test.
    var bitmap = new Graphics.BufferedBitmap({:width => 162, :height => 181,
        :palette => [0x000000, 0xFFFFFF, 0x555555, 0xAAAAAA,
                     0xFFAA00, 0xAA5500, 0xFF5500, 0xFFFF00,
                     0x55FFAA, 0x005555, 0x55AAFF, 0x000055,
                     0xFFAAAA, 0xFF5555, 0x0000FF, 0xFFFFAA]});
    var dc = bitmap.getDc();
    var digits = WatchUi.loadResource(Rez.Fonts.JerseyDay) as WatchUi.FontResource;
    var letters = WatchUi.loadResource(Rez.Fonts.JerseyMonth) as WatchUi.FontResource;
    var dayHeight = dc.getFontHeight(digits);
    var monthHeight = dc.getFontHeight(letters);
    Test.assert(dayHeight >= 8 && dayHeight <= 10);
    Test.assert(monthHeight >= 5 && monthHeight <= 7);
    Test.assert(dc.getTextWidthInPixels("30", digits) <= 19);
    Test.assert(dc.getTextWidthInPixels("May", letters) <= 19);

    var scene = new FineScene();
    var data = new FaceData();
    data.clock = "8:08";
    data.jerseyDay = "30";
    data.jerseyMonth = "Nov";
    scene.draw(dc, data, 0, FaceRules.CLOCK);
    data.night = true;
    data.jerseyDay = "1";
    data.jerseyMonth = "Dec";
    scene.draw(dc, data, 3, FaceRules.FINE);
    scene.release();
    return true;
}
