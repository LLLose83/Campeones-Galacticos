package view
{
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.utils.Dictionary;
   
   public class LayerFactory extends MovieClip
   {
      
      public static const BACKGROUND:String = "background";
      
      public static const SPECIALS:String = "specials";
      
      public static const FX_GAME_BACK:String = "fxGameBack";
      
      public static const GAME_COMPLEX:String = "GameComplex";
      
      public static const GAME_BACKGROUND:String = "GameBackground";
      
      public static const GAME_FOREGROUND:String = "GameForeground";
      
      public static const GAME_SHADOWS:String = "game_shadows";
      
      public static const GAME:String = "game";
      
      public static const FX_GAME_FRONT:String = "fxGameFront";
      
      public static const FOREGROUND:String = "foreground";
      
      public static const HUD:String = "hud";
      
      public static const UI:String = "ui";
      
      public static const TUTORIAL:String = "tutorial";
      
      private static var _instance:LayerFactory = null;
      
      protected var _container:DisplayObjectContainer = null;
      
      protected var _layers:Dictionary = null;
      
      protected var _initialized:Boolean = false;
      
      public function LayerFactory(param1:SingletonEnforcer)
      {
         super();
      }
      
      public static function get Instance() : LayerFactory
      {
         if(_instance == null)
         {
            _instance = new LayerFactory(new SingletonEnforcer());
         }
         return _instance;
      }
      
      public function Initialize(param1:DisplayObjectContainer, param2:Array = null) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:Array = null;
         if(!this._initialized)
         {
            this._initialized = true;
            this._container = param1;
            this._layers = new Dictionary();
            _loc3_ = int(param2.length);
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               _loc5_ = param2[_loc4_] as String;
               _loc6_ = param2[_loc4_] as Array;
               if(_loc5_ != null)
               {
                  this._layers[_loc5_] = new MovieClip();
                  (this._layers[_loc5_] as MovieClip).name = _loc5_;
                  this._container.addChild(this._layers[_loc5_]);
               }
               else if(_loc6_ != null)
               {
                  _loc5_ = _loc6_[0] as String;
                  this._layers[_loc5_] = this.CreateComplexLayer(_loc6_.splice(1));
                  this._container.addChild(this._layers[_loc5_]);
                  (this._layers[_loc5_] as MovieClip).name = _loc5_;
               }
               _loc4_++;
            }
         }
      }
      
      public function CreateComplexLayer(param1:Array = null) : MovieClip
      {
         var _loc5_:String = null;
         var _loc6_:Array = null;
         var _loc2_:MovieClip = new MovieClip();
         var _loc3_:int = int(param1.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = param1[_loc4_] as String;
            _loc6_ = param1[_loc4_] as Array;
            if(_loc5_ != null)
            {
               this._layers[_loc5_] = new MovieClip();
               (this._layers[_loc5_] as MovieClip).name = _loc5_;
               _loc2_.addChild(this._layers[_loc5_]);
            }
            else if(_loc6_ != null)
            {
               this._layers[_loc5_] = this.CreateComplexLayer(_loc6_);
               _loc2_.addChild(this._layers[_loc5_]);
            }
            _loc4_++;
         }
         return _loc2_;
      }
      
      public function GetLayer(param1:String) : MovieClip
      {
         return this._layers[param1] as MovieClip;
      }
   }
}

class SingletonEnforcer
{
   
   public function SingletonEnforcer()
   {
      super();
   }
}
