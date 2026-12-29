package battle
{
   import players.Player;
   import players.aliens.AlienInfo;
   import players.aliens.AlienInfoFactory;
   
   public class QuickBattle extends BattleGame
   {
      
      private var _battleInfo:BattleInfo;
      
      private var _AIWatchID:String;
      
      public function QuickBattle()
      {
         super();
         _gameType = GAME_QUICK_BATTLE;
      }
      
      override public function setUp(param1:Player) : void
      {
         super.setUp(param1);
         this._battleInfo = new BattleInfo();
         this._battleInfo.backGroundID = "background" + Math.ceil(Math.random() * 3);
         this.GenerateWatchID();
         if(ConfigLoader.Instance.Config["testing_fight"] == "true")
         {
            this.SetUpFromTestConfig();
         }
         else
         {
            this.SetUpFromPlayerInfo();
         }
      }
      
      private function GenerateWatchID() : void
      {
         var _loc1_:String = null;
         var _loc2_:Array = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         _loc1_ = _player.watchID;
         _loc2_ = new Array();
         _loc4_ = 1;
         while(_loc4_ <= 8)
         {
            _loc3_ = "Watch" + String(_loc4_);
            if(_loc3_ != _loc1_)
            {
               _loc2_.push(_loc3_);
            }
            _loc4_++;
         }
         this._AIWatchID = String(_loc2_[Math.ceil(Math.random() * _loc2_.length) - 1]);
      }
      
      private function SetUpFromPlayerInfo() : void
      {
         this._battleInfo.AIItems = "";
         this._battleInfo.aliensInfos = AlienInfoFactory.GetQuickFightAliensInfo(_player.GetMaxAlienLevel(),_player.getAliensChosenInfos());
         this.RandomizeAliensInfos();
      }
      
      private function RandomizeAliensInfos() : void
      {
         var _loc1_:int = 0;
         var _loc2_:AlienInfo = null;
         var _loc3_:int = 0;
         var _loc4_:Vector.<AlienInfo> = null;
         _loc4_ = this._battleInfo.aliensInfos;
         _loc1_ = 0;
         while(_loc1_ < _loc4_.length)
         {
            _loc3_ = Math.ceil(Math.random() * _loc4_.length) - 1;
            _loc2_ = _loc4_[_loc3_];
            _loc4_[_loc3_] = _loc4_[_loc1_];
            _loc4_[_loc1_] = _loc2_;
            _loc1_++;
         }
      }
      
      private function SetUpFromTestConfig() : void
      {
         var _loc1_:Array = null;
         var _loc2_:Object = null;
         var _loc3_:AlienInfo = null;
         var _loc4_:Array = null;
         var _loc5_:Object = null;
         this._battleInfo.aliensInfos = new Vector.<AlienInfo>();
         _loc1_ = JasonConfigLoader.Instance.data.test.player2aliens;
         for each(_loc2_ in _loc1_)
         {
            _loc3_ = AlienInfoFactory.GetPlayer2AlienInfo(String(_loc2_.alien),int(_loc2_.alienlevel),0,0,0);
            _loc3_.trainedStr = _loc3_.maxTrainedStr * Number(_loc2_.trainedstr);
            _loc3_.trainedDef = _loc3_.maxTrainedDef * Number(_loc2_.traineddef);
            _loc3_.trainedAgl = _loc3_.maxTraindedAgl * Number(_loc2_.trainedag);
            this._battleInfo.aliensInfos.push(_loc3_);
         }
         this._battleInfo.AIItems = "";
         _loc4_ = JasonConfigLoader.Instance.data.test.player2items;
         for each(_loc5_ in _loc4_)
         {
            if(this._battleInfo.AIItems == "")
            {
               this._battleInfo.AIItems += String(_loc5_.item);
            }
            else
            {
               this._battleInfo.AIItems += "," + String(_loc5_.item);
            }
         }
      }
      
      override public function getAIInventoryData() : String
      {
         return this._battleInfo.AIItems;
      }
      
      override public function getBattleBackgroundID() : String
      {
         return this._battleInfo.backGroundID;
      }
      
      override public function getAIAlienInfosForBattle() : Vector.<AlienInfo>
      {
         return this._battleInfo.aliensInfos;
      }
      
      override public function getAIAliensIdsForBattle() : String
      {
         var _loc2_:AlienInfo = null;
         var _loc1_:String = "";
         for each(_loc2_ in this._battleInfo.aliensInfos)
         {
            if(_loc1_ == "")
            {
               _loc1_ += _loc2_.alienID;
            }
            else
            {
               _loc1_ += "," + _loc2_.alienID;
            }
         }
         return _loc1_;
      }
      
      override public function destroy() : void
      {
         super.destroy();
         this._battleInfo.aliensInfos = null;
         this._battleInfo = null;
      }
      
      override public function getRewards() : Object
      {
         var _loc1_:Object = null;
         var _loc2_:AlienInfo = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         _loc3_ = 0;
         _loc4_ = 0;
         for each(_loc2_ in this._battleInfo.aliensInfos)
         {
            _loc3_ += int(_loc2_.money_value * _loc2_.lvl * 1);
            _loc4_ += int(_loc2_.xp_value * _loc2_.lvl * 1 / 7);
         }
         return {
            "PXP":_loc4_,
            "PGold":_loc3_,
            "Medals":"none",
            "AXP":_loc4_,
            "Alien":"none",
            "Item":"none"
         };
      }
      
      override public function getAIWatchId() : String
      {
         return this._AIWatchID;
      }
      
      override public function playMusic() : void
      {
         Sfx.FadeSound(Sfx.currentMusicPlaying);
         Sfx.PlayMusic("MusicBattle");
      }
   }
}

