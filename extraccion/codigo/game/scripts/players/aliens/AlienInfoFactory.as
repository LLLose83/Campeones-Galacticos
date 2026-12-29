package players.aliens
{
   import players.LevelCalculator;
   import txt.TextLoader;
   
   public class AlienInfoFactory
   {
      
      public function AlienInfoFactory()
      {
         super();
      }
      
      public static function GetPlayer1AlienInfo(param1:String, param2:String, param3:int, param4:int, param5:int, param6:int) : AlienInfo
      {
         var _loc7_:AlienInfo = null;
         var _loc8_:Object = null;
         _loc7_ = new AlienInfo();
         _loc7_.alienID = param1;
         _loc7_.name = param2;
         _loc7_.xp = param3;
         _loc7_.lvl = LevelCalculator.GetAlienLevel(param3);
         _loc8_ = {
            "str":1,
            "def":1,
            "agl":1
         };
         SetUpAlienDefaultInfo(_loc7_,true,_loc8_);
         _loc7_.trainedStr = param4;
         _loc7_.trainedDef = param5;
         _loc7_.trainedAgl = param6;
         return _loc7_;
      }
      
      public static function GetPlayer2AlienInfo(param1:String, param2:int, param3:int, param4:int, param5:int) : AlienInfo
      {
         var _loc6_:AlienInfo = null;
         var _loc7_:Object = null;
         _loc6_ = new AlienInfo();
         _loc7_ = GetRangeStatsMax(param2);
         _loc6_.alienID = param1;
         _loc6_.name = String(TextLoader.Instance.Texts[param1 + "Name"]);
         _loc6_.xp = 0;
         _loc6_.lvl = param2;
         SetUpAlienDefaultInfo(_loc6_,false,_loc7_);
         _loc6_.trainedStr = param3;
         _loc6_.trainedDef = param4;
         _loc6_.trainedAgl = param5;
         return _loc6_;
      }
      
      public static function GetQuickFightAliensInfo(param1:int, param2:Vector.<AlienInfo>) : Vector.<AlienInfo>
      {
         var _loc3_:Vector.<AlienInfo> = null;
         var _loc4_:Array = null;
         var _loc5_:Object = null;
         var _loc6_:AlienInfo = null;
         var _loc7_:Object = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:Boolean = false;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         _loc4_ = GeneratePossibleAliensList(param1);
         _loc3_ = new Vector.<AlienInfo>();
         _loc8_ = 0;
         for each(_loc7_ in _loc4_)
         {
            _loc8_ += int(_loc7_.chance);
         }
         _loc12_ = 0;
         while(_loc12_ < param2.length)
         {
            _loc6_ = new AlienInfo();
            _loc11_ = param2[_loc12_].lvl;
            if(_loc11_ <= 5)
            {
               _loc6_.lvl = _loc11_ - (Math.ceil(Math.random() * 3) - 1);
            }
            else if(_loc11_ <= 10)
            {
               if(Math.random() < 0.5)
               {
                  _loc6_.lvl = _loc11_ + (Math.ceil(Math.random() * 2) - 1);
               }
               else
               {
                  _loc6_.lvl = _loc11_ - (Math.ceil(Math.random() * 3) - 1);
               }
            }
            else if(Math.random() < 0.5)
            {
               _loc6_.lvl = _loc11_ + (Math.ceil(Math.random() * 3) - 1);
            }
            else
            {
               _loc6_.lvl = _loc11_ - (Math.ceil(Math.random() * 2) - 1);
            }
            if(_loc6_.lvl < 1)
            {
               _loc6_.lvl = 1;
            }
            else if(_loc6_.lvl > 99)
            {
               _loc6_.lvl = 99;
            }
            _loc5_ = GetRangeStatsMax(_loc6_.lvl);
            _loc9_ = Math.ceil(Math.random() * _loc8_);
            _loc10_ = true;
            _loc13_ = 0;
            while(_loc10_ && _loc13_ < _loc4_.length)
            {
               _loc7_ = _loc4_[_loc13_];
               if(!_loc7_.selected)
               {
                  _loc9_ -= int(_loc7_.chance);
                  if(_loc9_ <= 0)
                  {
                     _loc8_ -= int(_loc7_.chance);
                     _loc6_.alienID = String(_loc7_.id);
                     _loc7_.selected = true;
                     _loc10_ = false;
                  }
                  else
                  {
                     _loc13_++;
                  }
               }
               else
               {
                  _loc13_++;
               }
            }
            SetUpAlienDefaultInfo(_loc6_,false,_loc5_);
            _loc6_.name = String(TextLoader.Instance.Texts[_loc6_.alienID + "Name"]);
            _loc3_.push(_loc6_);
            _loc12_++;
         }
         return _loc3_;
      }
      
      public static function GetTournamentFightAliensInfos(param1:int, param2:Array) : Vector.<Vector.<AlienInfo>>
      {
         var _loc3_:String = null;
         var _loc4_:Vector.<Vector.<AlienInfo>> = null;
         var _loc5_:Vector.<AlienInfo> = null;
         var _loc6_:Array = null;
         var _loc7_:Object = null;
         var _loc8_:AlienInfo = null;
         var _loc9_:Object = null;
         var _loc10_:Object = null;
         var _loc11_:Object = null;
         var _loc12_:Object = null;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:Boolean = false;
         var _loc16_:int = 0;
         var _loc17_:int = 0;
         var _loc18_:int = 0;
         _loc3_ = "";
         for each(_loc10_ in param2)
         {
            for each(_loc9_ in _loc10_.aliens as Array)
            {
               if(String(_loc9_.alienID) != "Random")
               {
                  if(_loc3_ == "")
                  {
                     _loc3_ = String(_loc9_.alienID);
                  }
                  else
                  {
                     _loc3_ += "," + String(_loc9_.alienID);
                  }
               }
            }
         }
         _loc6_ = GeneratePossibleAliensList(param1,_loc3_);
         _loc4_ = new Vector.<Vector.<AlienInfo>>();
         for each(_loc10_ in param2)
         {
            _loc5_ = new Vector.<AlienInfo>();
            for each(_loc11_ in _loc6_)
            {
               _loc11_.selected = false;
            }
            for each(_loc9_ in _loc10_.aliens as Array)
            {
               _loc8_ = new AlienInfo();
               _loc8_.lvl = int(_loc9_.alienLevel);
               _loc7_ = GetRangeStatsMax(_loc8_.lvl);
               if(String(_loc9_.alienID) == "Random")
               {
                  _loc13_ = 0;
                  for each(_loc12_ in _loc6_)
                  {
                     if(!_loc12_.selected)
                     {
                        _loc13_ += int(_loc12_.chance);
                     }
                  }
                  _loc14_ = Math.ceil(Math.random() * _loc13_);
                  _loc15_ = true;
                  _loc18_ = 0;
                  while(_loc15_ && _loc18_ < _loc6_.length)
                  {
                     _loc11_ = _loc6_[_loc18_];
                     if(!_loc11_.selected)
                     {
                        _loc14_ -= int(_loc11_.chance);
                        if(_loc14_ <= 0)
                        {
                           _loc11_.chance = int(int(_loc11_.chance) / 2);
                           if(_loc11_.chance <= 0)
                           {
                              _loc11_.chance = 1;
                           }
                           _loc8_.alienID = String(_loc11_.id);
                           _loc11_.selected = true;
                           _loc15_ = false;
                        }
                        else
                        {
                           _loc18_++;
                        }
                     }
                     else
                     {
                        _loc18_++;
                     }
                  }
               }
               else
               {
                  _loc8_.alienID = String(_loc9_.alienID);
               }
               SetUpAlienDefaultInfo(_loc8_,false,_loc7_);
               _loc8_.trainedStr = _loc8_.maxTrainedStr * Number(_loc9_.trainedstr);
               _loc8_.trainedDef = _loc8_.maxTrainedDef * Number(_loc9_.traineddef);
               _loc8_.trainedAgl = _loc8_.maxTraindedAgl * Number(_loc9_.trainedag);
               _loc8_.name = String(TextLoader.Instance.Texts[_loc8_.alienID + "Name"]);
               _loc5_.push(_loc8_);
            }
            _loc4_.push(_loc5_);
         }
         return _loc4_;
      }
      
      public static function GeneratePossibleAliensList(param1:int, param2:String = "") : Array
      {
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:String = null;
         _loc6_ = String(JasonConfigLoader.Instance.data.availablealienslist);
         _loc5_ = new Array();
         _loc4_ = JasonConfigLoader.Instance.data.aliens as Array;
         for each(_loc3_ in _loc4_)
         {
            if(_loc6_.indexOf(String(_loc3_.id)) != -1)
            {
               if(_loc3_.ratios.alienlevelreq <= param1)
               {
                  if(param2.indexOf(String(_loc3_.id)) == -1)
                  {
                     _loc5_.push({
                        "id":String(_loc3_.id),
                        "chance":int(_loc3_.ratios.creationchance),
                        "selected":false
                     });
                  }
               }
            }
         }
         return _loc5_;
      }
      
      private static function GetRangeStatsMax(param1:int) : Object
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:Boolean = false;
         var _loc5_:Object = null;
         _loc2_ = JasonConfigLoader.Instance.data.ai_alien_stats_reduction as Array;
         _loc4_ = true;
         _loc3_ = 0;
         while(_loc4_ && _loc3_ < _loc2_.length)
         {
            _loc5_ = _loc2_[_loc3_];
            if(int(_loc5_.rangeMinLevel) <= param1 && param1 <= int(_loc5_.rangeMaxLevel))
            {
               _loc4_ = false;
            }
            else
            {
               _loc3_++;
            }
         }
         return Object(_loc5_.statsMax);
      }
      
      private static function SetUpAlienDefaultInfo(param1:AlienInfo, param2:Boolean = false, param3:Object = null) : void
      {
         var _loc4_:int = 0;
         var _loc5_:Boolean = false;
         var _loc6_:Array = null;
         var _loc7_:Object = null;
         var _loc8_:Object = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:int = 0;
         var _loc16_:int = 0;
         _loc6_ = JasonConfigLoader.Instance.data.aliens;
         _loc4_ = 0;
         _loc5_ = true;
         while(_loc4_ < _loc6_.length && _loc5_)
         {
            _loc7_ = _loc6_[_loc4_];
            if(String(_loc7_.id) == param1.alienID)
            {
               _loc8_ = JasonConfigLoader.Instance.data.alienStats;
               _loc9_ = Number(_loc8_.baseHP) + (param1.lvl - 1) * Number(_loc8_.deltaHP) + param1.lvl / 2;
               _loc10_ = Number(_loc8_.baseMP) + (param1.lvl - 1) * Number(_loc8_.deltaMP) + param1.lvl / 2;
               _loc11_ = Number(_loc8_.baseSTR) + (param1.lvl - 1) * Number(_loc8_.deltaSTR) + param1.lvl / 2;
               _loc12_ = Number(_loc8_.baseDEF) + (param1.lvl - 1) * Number(_loc8_.deltaDEF) + param1.lvl / 2;
               _loc13_ = Number(_loc8_.baseAGL) + (param1.lvl - 1) * Number(_loc8_.deltaAGL) + param1.lvl / 2;
               _loc14_ = param1.lvl * Number(_loc8_.trainingDeltaSTR) + param1.lvl / 2;
               _loc15_ = param1.lvl * Number(_loc8_.trainingDeltaDEF) + param1.lvl / 2;
               _loc16_ = param1.lvl * Number(_loc8_.trainingDeltaAGL) + param1.lvl / 2;
               param1.hp = param1.current_hp = _loc9_ * (int(_loc7_.ratios.hp) / 100);
               param1.mp = param1.current_mp = _loc10_ * (int(_loc7_.ratios.mp) / 100);
               param1.strength = _loc11_ * (int(_loc7_.ratios.str) / 100) * Number(param3.str);
               param1.defense = _loc12_ * (int(_loc7_.ratios.def) / 100) * Number(param3.def);
               param1.agility = _loc13_ * (int(_loc7_.ratios.ag) / 100) * Number(param3.agl);
               param1.maxTrainedStr = _loc14_ * (int(_loc7_.ratios.str) / 100) * Number(param3.str);
               param1.maxTrainedDef = _loc15_ * (int(_loc7_.ratios.def) / 100) * Number(param3.def);
               param1.maxTraindedAgl = _loc16_ * (int(_loc7_.ratios.ag) / 100) * Number(param3.agl);
               param1.money_value = int(_loc7_.ratios.mv);
               param1.xp_value = int(_loc7_.ratios.xv);
               param1.alienData = _loc7_;
               _loc5_ = false;
            }
            else
            {
               _loc4_++;
            }
         }
      }
   }
}

