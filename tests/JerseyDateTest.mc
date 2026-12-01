import Toybox.Lang;
import Toybox.Test;
import Toybox.Time;
import Toybox.Time.Gregorian;

(:test)
function jerseyAtLocalMidnight(logger as Test.Logger) as Boolean {
    var face = new FaceData();
    // Choose a UTC instant, then translate it to civil midnight in the test
    // device's own zone. Each sample is away from daylight-saving transitions.
    var cases = [
        [2026, 12, 1, "30", "Nov", "1", "Dec"],
        [2027, 1, 1, "31", "Dec", "1", "Jan"],
        [2024, 2, 29, "28", "Feb", "29", "Feb"],
        [2024, 3, 1, "29", "Feb", "1", "Mar"],
        [2025, 3, 1, "28", "Feb", "1", "Mar"]
    ];
    for (var i = 0; i < cases.size(); i += 1) {
        var row = cases[i];
        var utc = Gregorian.moment({:year => row[0] as Number, :month => row[1] as Number,
            :day => row[2] as Number, :hour => 0, :minute => 0, :second => 0});
        var local = Gregorian.info(utc, Time.FORMAT_SHORT);
        var asUtc = Gregorian.moment({:year => local.year, :month => local.month as Number,
            :day => local.day, :hour => local.hour, :minute => local.min, :second => local.sec});
        var midnight = utc.value() + (utc.value() - asUtc.value());
        face.updateClock(new Time.Moment(midnight - 1), true);
        Test.assertEqual("23:59", face.clock);
        Test.assertEqual(row[3], face.jerseyDay);
        Test.assertEqual(row[4], face.jerseyMonth);
        face.updateClock(new Time.Moment(midnight), false);
        Test.assertEqual("12:00", face.clock);
        Test.assertEqual(row[5], face.jerseyDay);
        Test.assertEqual(row[6], face.jerseyMonth);
    }
    return true;
}
