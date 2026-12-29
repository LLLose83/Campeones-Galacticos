package
{
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.geom.Point;
   
   public class GameContext
   {
      
      private static var _basePath:String = "";
      
      private static var _lang:String = "";
      
      private static var _stage:Stage = null;
      
      private static var _gameSprite:Sprite = null;
      
      private static var _globalScreenPos:Point = null;
      
      private static var _gameWidth:int = 600;
      
      private static var _gameHeight:int = 400;
      
      private static var _debugMode:Boolean = false;
      
      public function GameContext()
      {
         super();
      }
      
      public static function Initialize(param1:Sprite, param2:int, param3:int, param4:Boolean, param5:String) : void
      {
         _gameSprite = param1;
         _stage = param1.stage;
         _globalScreenPos = _gameSprite.localToGlobal(new Point(0,0));
         _gameWidth = param2;
         _gameHeight = param3;
         _debugMode = param4;
         _lang = param5;
      }
      
      public static function get BasePath() : String
      {
         return _basePath;
      }
      
      public static function set BasePath(param1:String) : void
      {
         _basePath = param1;
      }
      
      public static function get Lang() : String
      {
         return _lang;
      }
      
      public static function set Lang(param1:String) : void
      {
         _lang = param1;
      }
      
      public static function get GlobalStage() : Stage
      {
         return _stage;
      }
      
      public static function get GameSprite() : Sprite
      {
         return _gameSprite;
      }
      
      public static function get GlobalScreenPos() : Point
      {
         return _globalScreenPos;
      }
      
      public static function get GameWidth() : int
      {
         return _gameWidth;
      }
      
      public static function get GameHeight() : int
      {
         return _gameHeight;
      }
      
      public static function get DebugMode() : Boolean
      {
         return _debugMode;
      }
   }
}

