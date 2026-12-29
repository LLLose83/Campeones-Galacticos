package
{
   import flash.utils.Dictionary;
   import utils.MathUtils;
   
   public class Config
   {
      
      public static const music_id_silence:String = "MusicSilence";
      
      public static const sfx_id_hit:String = "Hit";
      
      public static var language:String = "";
      
      public static var online:Boolean = false;
      
      public static var shared_object_name:String = "sarasa";
      
      public static var load_level_assets:Boolean = false;
      
      public static var game_width:Number = 850;
      
      public static var game_height:Number = 550;
      
      public static var external_swf_wght_pct:Number = 95;
      
      public static var master_volume:Number = 1;
      
      public static var nivel_inicial:int = 1;
      
      public static var dificultad_inicial:String = "a";
      
      public static var current_level_music_id:String = "MusicInGame4";
      
      public static var reset_achievements_each_session:Boolean = false;
      
      public static var global_sfx_ids:Array = null;
      
      public static var skills_sfx_ids:Array = null;
      
      public static var global_music_ids:Array = null;
      
      public static var debug_attack_area:Boolean = false;
      
      public static var debug:Boolean = false;
      
      public static var floor_y:Number = 300;
      
      private static var gObjectsToDebug:Dictionary = null;
      
      public static var use_tracking:Boolean = true;
      
      public static var use_codes:Boolean = true;
      
      public static var use_badges:Boolean = true;
      
      public static var test_badges:Boolean = true;
      
      public function Config()
      {
         super();
      }
      
      public static function Initialize() : void
      {
         var _loc1_:Array = null;
         var _loc2_:String = null;
         if(language == "")
         {
            language = getValue("language");
         }
         online = getValue("online") == "true";
         load_level_assets = getValue("load_level_assets") == "true";
         shared_object_name = getValue("shared_object_name");
         game_width = getValue("game_width");
         game_height = getValue("game_height");
         master_volume = getValue("master_volume");
         global_sfx_ids = String(getValue("global_sfx_ids")).split(",");
         skills_sfx_ids = String(getValue("skills_sfx_ids")).split(",");
         global_music_ids = String(getValue("global_music_ids")).split(",");
         debug_attack_area = getValue("debug_attack_area") == "true";
         debug = getValue("debug") == "true";
         use_tracking = ConfigLoader.Instance.Config["use_tracking"] == "true";
         use_codes = ConfigLoader.Instance.Config["use_codes"] == "true";
         use_badges = ConfigLoader.Instance.Config["use_badges"] == "true";
         test_badges = ConfigLoader.Instance.Config["test_badges"] == "true";
         external_swf_wght_pct = getValue("external_swf_wght_pct");
         if(ConfigLoader.Instance.Config["game_objects_to_debug"] != "")
         {
            gObjectsToDebug = new Dictionary();
            _loc1_ = String(ConfigLoader.Instance.Config["game_objects_to_debug"]).split(",");
            for each(_loc2_ in _loc1_)
            {
               gObjectsToDebug[_loc2_] = true;
            }
         }
      }
      
      public static function UpdateValues(param1:int = 1, param2:String = "c") : void
      {
         current_level_music_id = getValue("music_id",param1,param2);
      }
      
      public static function GetInterpolatedValue(param1:String, param2:Number, param3:String = "") : Number
      {
         var _loc10_:String = null;
         var _loc11_:Array = null;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc4_:Number = Number.NEGATIVE_INFINITY;
         var _loc5_:Number = 0;
         var _loc6_:String = Config.getValueDifficultySuffix(param1,param3);
         var _loc7_:Array = _loc6_.split(";");
         var _loc8_:int = int(_loc7_.length);
         var _loc9_:int = 0;
         while(_loc9_ < _loc8_)
         {
            _loc10_ = _loc7_[_loc9_];
            _loc11_ = _loc10_.split(",");
            _loc12_ = Number(_loc11_[0]);
            _loc13_ = Number(_loc11_[1]);
            if(_loc4_ <= param2 && param2 <= _loc12_)
            {
               if(_loc9_ == 0)
               {
                  return _loc13_;
               }
               return MathUtils.linearInterpolationY(_loc5_,_loc13_,_loc4_,_loc12_,param2);
            }
            if(_loc9_ == _loc8_ - 1)
            {
               return _loc13_;
            }
            _loc4_ = _loc12_;
            _loc5_ = _loc13_;
            _loc9_++;
         }
         return _loc5_;
      }
      
      public static function getValue(param1:String, param2:int = -999, param3:String = "") : *
      {
         Debugger.Log("GET VALUE " + param1 + " [" + param2 + param3 + "]");
         var _loc4_:String = "";
         var _loc5_:Dictionary = ConfigLoader.Instance.Config;
         if(param2 != -999)
         {
            _loc4_ = param1 + "_level_" + param2.toString() + param3;
            if(_loc5_[_loc4_] != undefined)
            {
               return _loc5_[_loc4_];
            }
            _loc4_ = param1 + "_level_" + param2.toString();
            if(_loc5_[_loc4_] != undefined)
            {
               return _loc5_[_loc4_];
            }
         }
         return _loc5_[param1];
      }
      
      public static function getValueSpecialSuffix(param1:String, param2:String = "") : *
      {
         Debugger.Log("GET VALUE W/SUFFIX " + param1 + " [" + param2 + "]");
         var _loc3_:String = "";
         var _loc4_:Dictionary = ConfigLoader.Instance.Config;
         if(param2 != "" && param2 != "por-defecto")
         {
            _loc3_ = param1 + "--" + param2;
            trace("Looking for specific (" + _loc3_ + ")");
            if(_loc4_[_loc3_] != undefined)
            {
               return _loc4_[_loc3_];
            }
         }
         return _loc4_[param1];
      }
      
      public static function getValueDifficultySuffix(param1:String, param2:String = "") : *
      {
         Debugger.Log("GET VALUE DIFFICULTY SUFFIX " + param1 + " [" + param2 + "]");
         var _loc3_:String = "";
         var _loc4_:Dictionary = ConfigLoader.Instance.Config;
         if(param2 != "")
         {
            _loc3_ = param1 + "--" + param2;
            if(_loc4_[_loc3_] != undefined)
            {
               return _loc4_[_loc3_];
            }
         }
         return _loc4_[param1];
      }
      
      public static function debugThisGameObject(param1:String) : Boolean
      {
         return debug && (!gObjectsToDebug || Boolean(gObjectsToDebug[param1]));
      }
      
      public static function valueInList(param1:String, param2:String, param3:String = ",") : Boolean
      {
         var _loc6_:String = null;
         var _loc4_:String = ConfigLoader.Instance.Config[param2];
         var _loc5_:Array = _loc4_.split(param3);
         for each(_loc6_ in _loc5_)
         {
            if(param1 == _loc6_)
            {
               return true;
            }
         }
         return false;
      }
   }
}

