package players
{
   import players.aliens.Alien;
   import players.aliens.AlienInfo;
   import players.aliens.AlienInfoFactory;
   import players.items.Inventory;
   import txt.TextLoader;
   
   public class Player
   {
      
      private var _watchID:String;
      
      private var _inventory:Inventory;
      
      private var _battleAliens:Vector.<Alien>;
      
      private var _aliensInfo:Vector.<AlienInfo>;
      
      private var _playerAliens:Array;
      
      private var _aliensChosen:Array;
      
      private var _gold:int;
      
      private var _xp:int;
      
      private var _level:int;
      
      private var _medals:Array;
      
      public function Player()
      {
         super();
         this._inventory = new Inventory();
         this.LoadData();
         this.LoadAliensInfo();
         this.LoadInventory();
      }
      
      public function LoadData() : void
      {
         if(ConfigLoader.Instance.Config["load_player_info_from_so"] == "true")
         {
            this._watchID = String(Persistence.getValue("playerWatch"));
            this._gold = int(Persistence.getValue("playerGold"));
            this.xp = int(Persistence.getValue("playerXP"));
            this._medals = Persistence.getValue("playerMedals") as Array;
         }
         else
         {
            this._watchID = "Watch1";
            this._gold = int(JasonConfigLoader.Instance.data.general.starting_gold);
            this.xp = int(JasonConfigLoader.Instance.data.general.starting_xp);
            this._medals = new Array();
         }
      }
      
      private function LoadInventory() : void
      {
         var _loc1_:Array = null;
         var _loc2_:Object = null;
         if(ConfigLoader.Instance.Config["load_player_inventory_from_so"] == "true")
         {
            _loc1_ = Persistence.getValue("inventory") as Array;
            if(_loc1_ != null)
            {
               for each(_loc2_ in _loc1_)
               {
                  this._inventory.AddItem(String(_loc2_.id),int(_loc2_.amount));
               }
            }
         }
         else
         {
            _loc1_ = JasonConfigLoader.Instance.data.test.player1items;
            for each(_loc2_ in _loc1_)
            {
               this._inventory.AddItem(String(_loc2_.item));
            }
         }
      }
      
      public function GetMaxAlienLevel() : int
      {
         var _loc1_:AlienInfo = null;
         var _loc2_:int = -1;
         for each(_loc1_ in this._aliensInfo)
         {
            if(_loc1_.lvl > _loc2_)
            {
               _loc2_ = _loc1_.lvl;
            }
         }
         return _loc2_;
      }
      
      public function GetTeamLeaderID() : String
      {
         var _loc1_:String = null;
         var _loc2_:AlienInfo = null;
         var _loc3_:int = -1;
         var _loc4_:String = "";
         for each(_loc1_ in this._aliensChosen)
         {
            _loc2_ = this.getAlienInfoById(_loc1_);
            if(_loc2_.lvl > _loc3_)
            {
               _loc3_ = _loc2_.lvl;
               _loc4_ = _loc2_.alienID;
            }
         }
         return _loc4_;
      }
      
      private function LoadAliensInfo() : void
      {
         var _loc1_:Array = null;
         var _loc2_:Object = null;
         var _loc3_:AlienInfo = null;
         var _loc4_:String = null;
         this._aliensInfo = new Vector.<AlienInfo>();
         this._playerAliens = new Array();
         if(ConfigLoader.Instance.Config["load_player_aliens_from_so"] == "true")
         {
            _loc1_ = Persistence.getValue("aliens") as Array;
            for each(_loc4_ in _loc1_)
            {
               _loc2_ = Persistence.getValue("alien" + _loc4_ + "info");
               this._playerAliens.push(_loc4_);
               _loc3_ = AlienInfoFactory.GetPlayer1AlienInfo(_loc4_,String(_loc2_.name),int(_loc2_.xp),int(_loc2_.tstr),int(_loc2_.tdef),int(_loc2_.tagl));
               this._aliensInfo.push(_loc3_);
            }
         }
         else
         {
            _loc1_ = JasonConfigLoader.Instance.data.test.player1aliens;
            for each(_loc2_ in _loc1_)
            {
               this._playerAliens.push(String(_loc2_.alien));
               _loc3_ = AlienInfoFactory.GetPlayer1AlienInfo(String(_loc2_.alien),String(TextLoader.Instance.Texts[String(_loc2_.alien) + "Name"]),int(_loc2_.alienxp),0,0,0);
               _loc3_.trainedStr = _loc3_.maxTrainedStr * Number(_loc2_.trainedstr);
               _loc3_.trainedDef = _loc3_.maxTrainedDef * Number(_loc2_.traineddef);
               _loc3_.trainedAgl = _loc3_.maxTraindedAgl * Number(_loc2_.trainedag);
               this._aliensInfo.push(_loc3_);
            }
         }
      }
      
      public function getAlienInfoById(param1:String) : AlienInfo
      {
         var _loc2_:Boolean = false;
         var _loc3_:int = 0;
         var _loc4_:AlienInfo = null;
         _loc3_ = 0;
         _loc2_ = true;
         _loc4_ = null;
         while(_loc2_ && _loc3_ < this._aliensInfo.length)
         {
            if(this._aliensInfo[_loc3_].alienID == param1)
            {
               _loc4_ = this._aliensInfo[_loc3_];
               _loc2_ = false;
            }
            else
            {
               _loc3_++;
            }
         }
         return _loc4_;
      }
      
      public function setNewAlienInfo(param1:AlienInfo) : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:int = 0;
         _loc3_ = 0;
         _loc2_ = true;
         while(_loc2_ && _loc3_ < this._aliensInfo.length)
         {
            if(this._aliensInfo[_loc3_].alienID == param1.alienID)
            {
               this._aliensInfo[_loc3_] = param1;
               _loc2_ = false;
            }
            else
            {
               _loc3_++;
            }
         }
      }
      
      public function AliensChosen(param1:Array) : void
      {
         this._aliensChosen = param1;
      }
      
      public function CreateAliensForBattle() : Vector.<Alien>
      {
         var _loc1_:String = null;
         var _loc2_:Alien = null;
         var _loc3_:int = 0;
         var _loc4_:Boolean = false;
         this._battleAliens = new Vector.<Alien>();
         for each(_loc1_ in this._aliensChosen)
         {
            _loc3_ = 0;
            _loc4_ = true;
            while(_loc3_ < this._aliensInfo.length && _loc4_)
            {
               if(this._aliensInfo[_loc3_].alienID == _loc1_)
               {
                  _loc4_ = false;
                  this._battleAliens.push(new Alien(1,this._aliensInfo[_loc3_]));
               }
               else
               {
                  _loc3_++;
               }
            }
         }
         return this._battleAliens;
      }
      
      public function ChooseNextAlien() : int
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         _loc2_ = 0;
         _loc1_ = -1;
         while(_loc2_ < this._battleAliens.length && _loc1_ == -1)
         {
            if(this._battleAliens[_loc2_].currentHp > 0)
            {
               _loc1_ = _loc2_;
            }
            else
            {
               _loc2_++;
            }
         }
         return _loc1_;
      }
      
      public function getAliensChosenIds() : String
      {
         var _loc1_:String = null;
         var _loc2_:String = "";
         for each(_loc1_ in this._aliensChosen)
         {
            if(_loc2_ == "")
            {
               _loc2_ += _loc1_;
            }
            else
            {
               _loc2_ += "," + _loc1_;
            }
         }
         return _loc2_;
      }
      
      public function Destroy() : void
      {
         var _loc1_:Alien = null;
         for each(_loc1_ in this._battleAliens)
         {
            _loc1_.Destroy();
         }
         this._battleAliens = null;
      }
      
      public function getAliensChosenInfos() : Vector.<AlienInfo>
      {
         var _loc1_:String = null;
         var _loc2_:Alien = null;
         var _loc3_:int = 0;
         var _loc4_:Boolean = false;
         var _loc5_:Vector.<AlienInfo> = null;
         _loc5_ = new Vector.<AlienInfo>();
         for each(_loc1_ in this._aliensChosen)
         {
            _loc3_ = 0;
            _loc4_ = true;
            while(_loc3_ < this._aliensInfo.length && _loc4_)
            {
               if(this._aliensInfo[_loc3_].alienID == _loc1_)
               {
                  _loc4_ = false;
                  _loc5_.push(this._aliensInfo[_loc3_]);
               }
               else
               {
                  _loc3_++;
               }
            }
         }
         return _loc5_;
      }
      
      public function AddNewAlien(param1:String) : void
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:Boolean = false;
         var _loc6_:Object = null;
         var _loc7_:AlienInfo = null;
         var _loc8_:Array = null;
         _loc2_ = String(TextLoader.Instance.Texts[param1 + "Name"]);
         this._playerAliens.push(param1);
         _loc4_ = 0;
         _loc5_ = true;
         _loc3_ = JasonConfigLoader.Instance.data.playeraliensoffset as Array;
         while(_loc4_ < _loc3_.length && _loc5_)
         {
            _loc6_ = _loc3_[_loc4_];
            if(String(_loc6_.alien) == param1)
            {
               _loc5_ = false;
            }
            else
            {
               _loc4_++;
            }
         }
         if(_loc5_)
         {
            _loc7_ = AlienInfoFactory.GetPlayer1AlienInfo(param1,_loc2_,0,0,0,0);
            this._aliensInfo.push(_loc7_);
         }
         else
         {
            _loc7_ = AlienInfoFactory.GetPlayer1AlienInfo(param1,_loc2_,int(_loc6_.alienxp),int(_loc6_.trainedstr),int(_loc6_.traineddef),int(_loc6_.trainedag));
            this._aliensInfo.push(_loc7_);
         }
         if(this._aliensInfo.length == String(JasonConfigLoader.Instance.data.availablealienslist).split(",").length)
         {
            MainApp.instance.EarnBadge("collect_all_aliens");
         }
         _loc8_ = Persistence.getValue("aliens") as Array;
         _loc8_.push(param1);
         Persistence.setValues([["aliens",_loc8_],["alien" + param1 + "info",{
            "name":_loc2_,
            "xp":_loc7_.xp,
            "tstr":_loc7_.trainedStr,
            "tdef":_loc7_.trainedDef,
            "tagl":_loc7_.trainedAgl
         }]]);
      }
      
      public function AddMedal(param1:String) : void
      {
         var _loc2_:Array = null;
         this._medals.push(param1);
         _loc2_ = Persistence.getValue("playerMedals") as Array;
         _loc2_.push(param1);
         Persistence.setValue("playerMedals",_loc2_);
      }
      
      public function hasMedal(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         var _loc3_:Boolean = false;
         _loc2_ = 0;
         _loc3_ = true;
         while(_loc2_ < this._medals.length && _loc3_)
         {
            if(this._medals[_loc2_] == param1)
            {
               _loc3_ = false;
            }
            else
            {
               _loc2_++;
            }
         }
         return !_loc3_;
      }
      
      public function get gold() : int
      {
         return this._gold;
      }
      
      public function set gold(param1:int) : void
      {
         this._gold = param1;
         if(this._gold < 0)
         {
            this._gold = 0;
         }
      }
      
      public function get xp() : int
      {
         return this._xp;
      }
      
      public function set xp(param1:int) : void
      {
         this._xp = param1;
         this._level = LevelCalculator.GetPlayerLevel(this._xp);
      }
      
      public function get aliens() : Array
      {
         return this._playerAliens;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get inventory() : Inventory
      {
         return this._inventory;
      }
      
      public function get medals() : Array
      {
         return this._medals;
      }
      
      public function get watchID() : String
      {
         return this._watchID;
      }
      
      public function set watchID(param1:String) : void
      {
         this._watchID = param1;
      }
   }
}

