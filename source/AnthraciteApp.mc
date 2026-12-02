import Toybox.Application;

class AnthraciteApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [new AnthraciteView(), new AnthraciteDelegate()];
    }
}