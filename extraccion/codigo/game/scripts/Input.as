package
{
   import flash.display.DisplayObjectContainer;
   import flash.display.Stage;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   
   public class Input
   {
      
      private static var _mouseX:Number;
      
      private static var _mouseY:Number;
      
      private static var _mouseXSpeed:Number;
      
      private static var _mouseYSpeed:Number;
      
      private static var _mouseDown:int;
      
      private static var _target:DisplayObjectContainer;
      
      private static var _stage:Stage;
      
      private static var _doubleClickEnabled:Boolean;
      
      private static var _downs:Array = new Array();
      
      private static var _hits:Array = new Array();
      
      private static var _ignored:Array = new Array();
      
      private static var _keyCode:int = 0;
      
      private static var _delta:int = 0;
      
      private static var _mouseUp:int = 0;
      
      private static var _mouseHit:int = 0;
      
      private static var _mouseDobleClick:int = 0;
      
      private static var _mouseUpdate:Boolean = true;
      
      public static const A:uint = 65;
      
      public static const B:uint = 66;
      
      public static const C:uint = 67;
      
      public static const D:uint = 68;
      
      public static const E:uint = 69;
      
      public static const F:uint = 70;
      
      public static const G:uint = 71;
      
      public static const H:uint = 72;
      
      public static const I:uint = 73;
      
      public static const J:uint = 74;
      
      public static const K:uint = 75;
      
      public static const L:uint = 76;
      
      public static const M:uint = 77;
      
      public static const N:uint = 78;
      
      public static const O:uint = 79;
      
      public static const P:uint = 80;
      
      public static const Q:uint = 81;
      
      public static const R:uint = 82;
      
      public static const S:uint = 83;
      
      public static const T:uint = 84;
      
      public static const U:uint = 85;
      
      public static const V:uint = 86;
      
      public static const W:uint = 87;
      
      public static const X:uint = 88;
      
      public static const Y:uint = 89;
      
      public static const Z:uint = 90;
      
      public static const ALTERNATE:uint = 18;
      
      public static const BACKQUOTE:uint = 192;
      
      public static const BACKSLASH:uint = 220;
      
      public static const BACKSPACE:uint = 8;
      
      public static const CAPS_LOCK:uint = 20;
      
      public static const COMMA:uint = 188;
      
      public static const COMMAND:uint = 19;
      
      public static const CONTROL:uint = 17;
      
      public static const DELETE:uint = 46;
      
      public static const DOWN:uint = 40;
      
      public static const END:uint = 35;
      
      public static const ENTER:uint = 13;
      
      public static const EQUAL:uint = 187;
      
      public static const ESCAPE:uint = 27;
      
      public static const F1:uint = 112;
      
      public static const F10:uint = 121;
      
      public static const F11:uint = 122;
      
      public static const F12:uint = 123;
      
      public static const F13:uint = 124;
      
      public static const F14:uint = 125;
      
      public static const F15:uint = 126;
      
      public static const F2:uint = 113;
      
      public static const F3:uint = 114;
      
      public static const F4:uint = 115;
      
      public static const F5:uint = 116;
      
      public static const F6:uint = 117;
      
      public static const F7:uint = 118;
      
      public static const F8:uint = 119;
      
      public static const F9:uint = 120;
      
      public static const HOME:uint = 36;
      
      public static const INSERT:uint = 45;
      
      public static const LEFT:uint = 37;
      
      public static const LEFTBRACKET:uint = 219;
      
      public static const MINUS:uint = 189;
      
      public static const NUMBER_0:uint = 48;
      
      public static const NUMBER_1:uint = 49;
      
      public static const NUMBER_2:uint = 50;
      
      public static const NUMBER_3:uint = 51;
      
      public static const NUMBER_4:uint = 52;
      
      public static const NUMBER_5:uint = 53;
      
      public static const NUMBER_6:uint = 54;
      
      public static const NUMBER_7:uint = 55;
      
      public static const NUMBER_8:uint = 56;
      
      public static const NUMBER_9:uint = 57;
      
      public static const NUMPAD:uint = 21;
      
      public static const NUMPAD_0:uint = 96;
      
      public static const NUMPAD_1:uint = 97;
      
      public static const NUMPAD_2:uint = 98;
      
      public static const NUMPAD_3:uint = 99;
      
      public static const NUMPAD_4:uint = 100;
      
      public static const NUMPAD_5:uint = 101;
      
      public static const NUMPAD_6:uint = 102;
      
      public static const NUMPAD_7:uint = 103;
      
      public static const NUMPAD_8:uint = 104;
      
      public static const NUMPAD_9:uint = 105;
      
      public static const NUMPAD_ADD:uint = 107;
      
      public static const NUMPAD_DECIMAL:uint = 110;
      
      public static const NUMPAD_DIVIDE:uint = 111;
      
      public static const NUMPAD_ENTER:uint = 108;
      
      public static const NUMPAD_MULTIPLY:uint = 106;
      
      public static const NUMPAD_SUBTRACT:uint = 109;
      
      public static const PAGE_DOWN:uint = 34;
      
      public static const PAGE_UP:uint = 33;
      
      public static const PERIOD:uint = 190;
      
      public static const QUOTE:uint = 222;
      
      public static const RIGHT:uint = 39;
      
      public static const RIGHTBRACKET:uint = 221;
      
      public static const SEMICOLON:uint = 186;
      
      public static const SHIFT:uint = 16;
      
      public static const SLASH:uint = 191;
      
      public static const SPACE:uint = 32;
      
      public static const TAB:uint = 9;
      
      public static const UP:uint = 38;
      
      public function Input()
      {
         super();
      }
      
      public static function initialize(param1:DisplayObjectContainer) : void
      {
         _target = param1;
         if(_target.stage == null)
         {
            return;
         }
         _stage = param1.stage;
         _mouseX = _stage.mouseX;
         _mouseY = _stage.mouseY;
         _stage.removeEventListener(MouseEvent.MOUSE_MOVE,mouseUpdate);
         _stage.removeEventListener(KeyboardEvent.KEY_DOWN,keyDownEvent);
         _stage.removeEventListener(KeyboardEvent.KEY_UP,keyUpEvent);
         _stage.removeEventListener(MouseEvent.MOUSE_DOWN,mouseDownEvent);
         _stage.removeEventListener(MouseEvent.MOUSE_UP,mouseUpEvent);
         _stage.removeEventListener(MouseEvent.MOUSE_WHEEL,mouseWheelEvent);
         _stage.addEventListener(MouseEvent.MOUSE_MOVE,mouseUpdate);
         _stage.addEventListener(KeyboardEvent.KEY_DOWN,keyDownEvent);
         _stage.addEventListener(KeyboardEvent.KEY_UP,keyUpEvent);
         _stage.addEventListener(MouseEvent.MOUSE_DOWN,mouseDownEvent);
         _stage.addEventListener(MouseEvent.MOUSE_UP,mouseUpEvent);
         _stage.addEventListener(MouseEvent.MOUSE_WHEEL,mouseWheelEvent);
         doubleClickEnabled = _doubleClickEnabled;
      }
      
      private static function mouseUpdate(param1:MouseEvent) : void
      {
         _mouseUpdate = true;
      }
      
      public static function reset() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < 255)
         {
            _downs[_loc1_] = false;
            _hits[_loc1_] = false;
            _ignored[_loc1_] = false;
            _loc1_++;
         }
         _mouseXSpeed = 0;
         _mouseYSpeed = 0;
         _mouseUp = 0;
         _mouseDown = 0;
         _mouseDobleClick = 0;
         _mouseHit = 0;
      }
      
      private static function sendKeys(param1:int) : void
      {
         if(_ignored[param1])
         {
            return;
         }
         if(!_downs[param1])
         {
            _hits[param1] = true;
         }
         _downs[param1] = true;
      }
      
      public static function update() : void
      {
         if(!_stage)
         {
            return;
         }
         if(_mouseUpdate)
         {
            _mouseXSpeed = _stage.mouseX - _mouseX;
            _mouseYSpeed = _stage.mouseY - _mouseY;
            _mouseUpdate = false;
         }
         else
         {
            _mouseXSpeed = 0;
            _mouseYSpeed = 0;
         }
         _mouseX = _stage.mouseX;
         _mouseY = _stage.mouseY;
      }
      
      private static function keyDownEvent(param1:KeyboardEvent) : void
      {
         if(_ignored[param1.keyCode])
         {
            return;
         }
         if(!_downs[param1.keyCode])
         {
            _hits[param1.keyCode] = true;
         }
         _downs[param1.keyCode] = true;
         _keyCode = param1.keyCode;
      }
      
      private static function keyUpEvent(param1:KeyboardEvent) : void
      {
         _downs[param1.keyCode] = false;
         _hits[param1.keyCode] = false;
         _keyCode = 0;
      }
      
      private static function mouseDownEvent(param1:MouseEvent) : void
      {
         _mouseDown = 1;
         _mouseHit = 1;
         _mouseUp = 0;
      }
      
      private static function mouseWheelEvent(param1:MouseEvent) : void
      {
         _delta = param1.delta;
      }
      
      private static function mouseUpEvent(param1:MouseEvent) : void
      {
         _mouseDown = 0;
         _mouseHit = 0;
         _mouseUp = 1;
      }
      
      private static function mouseDobleClickEvent(param1:MouseEvent) : void
      {
         _mouseDobleClick = 1;
      }
      
      public static function get keyCode() : int
      {
         return _keyCode;
      }
      
      public static function keyDown(param1:int) : Boolean
      {
         return _downs[param1];
      }
      
      public static function keyHit(param1:int) : Boolean
      {
         if(_hits[param1])
         {
            _hits[param1] = false;
            return true;
         }
         return false;
      }
      
      public static function get mouseHit() : int
      {
         var _loc1_:int = _mouseHit;
         _mouseHit = 0;
         return _loc1_;
      }
      
      public static function get mouseDobleClick() : int
      {
         var _loc1_:int = _mouseDobleClick;
         _mouseDobleClick = 0;
         return _loc1_;
      }
      
      public static function get delta() : int
      {
         var _loc1_:int = _delta;
         _delta = 0;
         return _loc1_;
      }
      
      public static function set delta(param1:int) : void
      {
         _delta = param1;
      }
      
      public static function get mouseUp() : int
      {
         var _loc1_:int = _mouseUp;
         _mouseUp = 0;
         return _loc1_;
      }
      
      public static function get mouseYSpeed() : Number
      {
         return _mouseYSpeed;
      }
      
      public static function get mouseDown() : int
      {
         return _mouseDown;
      }
      
      public static function get mouseXSpeed() : Number
      {
         return _mouseXSpeed;
      }
      
      public static function get mouseY() : Number
      {
         return _mouseY;
      }
      
      public static function set mouseY(param1:Number) : void
      {
         _mouseY = param1;
      }
      
      public static function get mouseX() : Number
      {
         return _mouseX;
      }
      
      public static function set mouseX(param1:Number) : void
      {
         _mouseX = param1;
      }
      
      public static function get doubleClickEnabled() : Boolean
      {
         return _doubleClickEnabled;
      }
      
      public static function set doubleClickEnabled(param1:Boolean) : void
      {
         _doubleClickEnabled = param1;
         if(_target)
         {
            _target.removeEventListener(MouseEvent.DOUBLE_CLICK,mouseDobleClickEvent);
            _target.doubleClickEnabled = param1;
            if(param1)
            {
               _target.addEventListener(MouseEvent.DOUBLE_CLICK,mouseDobleClickEvent);
            }
         }
         if(_stage)
         {
            _stage.removeEventListener(MouseEvent.DOUBLE_CLICK,mouseDobleClickEvent);
            _stage.doubleClickEnabled = param1;
            if(param1)
            {
               _stage.addEventListener(MouseEvent.DOUBLE_CLICK,mouseDobleClickEvent);
            }
         }
      }
      
      public static function ignoreKey(param1:int) : *
      {
         _ignored[param1] = true;
         _hits[param1] = false;
         _downs[param1] = false;
      }
      
      public static function unignoreKey(param1:int) : *
      {
         _ignored[param1] = false;
      }
      
      public static function unignoreAllKeys() : *
      {
         var _loc1_:int = 0;
         while(_loc1_ < 255)
         {
            _ignored[_loc1_] = false;
            _loc1_++;
         }
      }
      
      public static function ignoreAllKeys() : *
      {
         var _loc1_:int = 0;
         while(_loc1_ < 255)
         {
            _ignored[_loc1_] = true;
            _hits[_loc1_] = false;
            _downs[_loc1_] = false;
            _loc1_++;
         }
      }
   }
}

