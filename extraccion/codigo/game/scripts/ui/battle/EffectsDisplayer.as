package ui.battle
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.text.TextField;
   import players.aliens.Alien;
   import players.effects.Effect;
   import players.effects.EffectsFactory;
   import txt.TextLoader;
   import view.LayerFactory;
   
   public class EffectsDisplayer
   {
      
      private const EFFECT_COMMON:int = 0;
      
      private const EFFECT_NEW:int = 1;
      
      private const EFFECT_APPLY:int = 2;
      
      private const EFFECT_GONE:int = 3;
      
      private const EFFECT_MAIN_STAT:int = 4;
      
      private const FX_HP:String = "hp_mc";
      
      private const FX_MP:String = "mp_mc";
      
      private const FX_STAT:String = "stat_mc";
      
      private const FX_DODGE:String = "dodge_mc";
      
      private const FX_CRITICAL:String = "critical_hit_mc";
      
      private const FX_POSITIVE:String = "positive_effect_mc";
      
      private const FX_NEGATIVE:String = "negative_effect_mc";
      
      private var _onCurrentDisplayComplete:Function;
      
      private var _showingState:int;
      
      private var _currentCommonEffectIndex:int;
      
      private var _currentCommonEffects:Vector.<MovieClip>;
      
      private var _currentComplexEffectIndex:int;
      
      private var _currentComplexEffects:Vector.<Effect>;
      
      private var _fxLeftCount:int;
      
      private var _battleHUD:BattleHUD;
      
      private var _FXPOOL:Vector.<MovieClip>;
      
      private var _FXPOOL_index:int;
      
      private var _HUDsUpdating:int;
      
      private var _P1_fx_on_alien:MovieClip;
      
      private var _P2_fx_on_alien:MovieClip;
      
      private var _alien1:Alien;
      
      private var _alien2:Alien;
      
      public function EffectsDisplayer(param1:BattleHUD)
      {
         super();
         this._battleHUD = param1;
         this._FXPOOL = new Vector.<MovieClip>();
         this._FXPOOL_index = 0;
         this._fxLeftCount = 0;
         this._HUDsUpdating = 0;
         this._P1_fx_on_alien = MovieClip(this._battleHUD.view.getChildByName("P1_fx_on_alien"));
         this._P2_fx_on_alien = MovieClip(this._battleHUD.view.getChildByName("P2_fx_on_alien"));
         this._P1_fx_on_alien.visible = false;
         this._P2_fx_on_alien.visible = false;
         var _loc2_:int = 0;
         while(_loc2_ < 8)
         {
            this._FXPOOL.push(MovieClip(ExternalLoader.Instance.GetNewInstance("EffectFxInAsset","battlehud.swf")));
            _loc2_++;
         }
      }
      
      private function GetFXFromPool() : MovieClip
      {
         var _loc1_:MovieClip = null;
         _loc1_ = this._FXPOOL[this._FXPOOL_index];
         ++this._FXPOOL_index;
         if(this._FXPOOL_index >= this._FXPOOL.length)
         {
            this._FXPOOL_index = 0;
         }
         return _loc1_;
      }
      
      private function CreateFXIN(param1:String, param2:int) : MovieClip
      {
         var _loc3_:MovieClip = null;
         var _loc4_:MovieClip = null;
         var _loc5_:int = 0;
         _loc4_ = this.GetFXFromPool();
         _loc3_ = MovieClip(_loc4_.getChildByName("container_mc"));
         _loc5_ = 0;
         while(_loc5_ < _loc3_.numChildren)
         {
            _loc3_.getChildAt(_loc5_).visible = false;
            _loc5_++;
         }
         _loc3_.getChildByName(param1).visible = true;
         _loc4_.addEventListener("showNextFx",this.onShowNextFx);
         _loc4_.addEventListener("fxEnd",this.onFxEnd);
         if(param2 == 1)
         {
            _loc4_.x = 240;
            _loc4_.y = 300;
         }
         else
         {
            _loc4_.x = 610;
            _loc4_.y = 300;
         }
         return _loc4_;
      }
      
      public function ShowAttackHit(param1:int, param2:int, param3:Boolean, param4:Function = null) : void
      {
         var _loc5_:MovieClip = null;
         this._onCurrentDisplayComplete = param4;
         this._currentCommonEffects = new Vector.<MovieClip>();
         this._showingState = this.EFFECT_MAIN_STAT;
         if(param3)
         {
            _loc5_ = this.CreateHPCriticalFX(param1,param2);
         }
         else
         {
            _loc5_ = this.CreateHPFX(param1,param2);
         }
         this._currentCommonEffects.push(_loc5_);
         this._fxLeftCount = this._currentCommonEffects.length;
         this._HUDsUpdating = 0;
         this._currentCommonEffectIndex = 0;
         this.Show();
      }
      
      public function ShowAttackDodged(param1:int, param2:Function = null) : void
      {
         var _loc3_:MovieClip = null;
         this._onCurrentDisplayComplete = param2;
         this._currentCommonEffects = new Vector.<MovieClip>();
         this._showingState = this.EFFECT_COMMON;
         _loc3_ = this.CreateFXIN(this.FX_DODGE,param1);
         this._currentCommonEffects.push(_loc3_);
         this._fxLeftCount = this._currentCommonEffects.length;
         this._HUDsUpdating = 0;
         this._currentCommonEffectIndex = 0;
         this.Show();
      }
      
      public function ShowPrimaryStatsChange(param1:int, param2:int, param3:int, param4:Function = null) : void
      {
         var _loc5_:MovieClip = null;
         this._onCurrentDisplayComplete = param4;
         this._currentComplexEffects = null;
         this._currentCommonEffects = new Vector.<MovieClip>();
         this._showingState = this.EFFECT_MAIN_STAT;
         if(param2 != 0)
         {
            _loc5_ = this.CreateHPFX(param1,param2);
            this._currentCommonEffects.push(_loc5_);
         }
         if(param3 != 0)
         {
            _loc5_ = this.CreateMPFX(param1,param3);
            this._currentCommonEffects.push(_loc5_);
         }
         this._fxLeftCount = this._currentCommonEffects.length;
         this._currentCommonEffectIndex = 0;
         this.Show();
      }
      
      public function ShowStatsChange(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int, param7:Function = null) : void
      {
         var _loc8_:MovieClip = null;
         this._onCurrentDisplayComplete = param7;
         this._currentComplexEffects = null;
         this._currentCommonEffects = new Vector.<MovieClip>();
         this._showingState = this.EFFECT_COMMON;
         if(param1 != 0)
         {
            _loc8_ = this.CreateFXIN(this.FX_STAT,1);
            if(param1 > 0)
            {
               MovieClip(MovieClip(_loc8_.getChildByName("container_mc")).getChildByName(this.FX_STAT)).gotoAndStop("strUp");
            }
            else
            {
               MovieClip(MovieClip(_loc8_.getChildByName("container_mc")).getChildByName(this.FX_STAT)).gotoAndStop("strDown");
            }
            this._currentCommonEffects.push(_loc8_);
         }
         if(param2 != 0)
         {
            _loc8_ = this.CreateFXIN(this.FX_STAT,1);
            if(param2 > 0)
            {
               MovieClip(MovieClip(_loc8_.getChildByName("container_mc")).getChildByName(this.FX_STAT)).gotoAndStop("defUp");
            }
            else
            {
               MovieClip(MovieClip(_loc8_.getChildByName("container_mc")).getChildByName(this.FX_STAT)).gotoAndStop("defDown");
            }
            this._currentCommonEffects.push(_loc8_);
         }
         if(param3 != 0)
         {
            _loc8_ = this.CreateFXIN(this.FX_STAT,1);
            if(param3 > 0)
            {
               MovieClip(MovieClip(_loc8_.getChildByName("container_mc")).getChildByName(this.FX_STAT)).gotoAndStop("aglUp");
            }
            else
            {
               MovieClip(MovieClip(_loc8_.getChildByName("container_mc")).getChildByName(this.FX_STAT)).gotoAndStop("aglDown");
            }
            this._currentCommonEffects.push(_loc8_);
         }
         if(param4 != 0)
         {
            _loc8_ = this.CreateFXIN(this.FX_STAT,2);
            if(param4 > 0)
            {
               MovieClip(MovieClip(_loc8_.getChildByName("container_mc")).getChildByName(this.FX_STAT)).gotoAndStop("strUp");
            }
            else
            {
               MovieClip(MovieClip(_loc8_.getChildByName("container_mc")).getChildByName(this.FX_STAT)).gotoAndStop("strDown");
            }
            this._currentCommonEffects.push(_loc8_);
         }
         if(param5 != 0)
         {
            _loc8_ = this.CreateFXIN(this.FX_STAT,2);
            if(param5 > 0)
            {
               MovieClip(MovieClip(_loc8_.getChildByName("container_mc")).getChildByName(this.FX_STAT)).gotoAndStop("defUp");
            }
            else
            {
               MovieClip(MovieClip(_loc8_.getChildByName("container_mc")).getChildByName(this.FX_STAT)).gotoAndStop("defDown");
            }
            this._currentCommonEffects.push(_loc8_);
         }
         if(param6 != 0)
         {
            _loc8_ = this.CreateFXIN(this.FX_STAT,2);
            if(param6 > 0)
            {
               MovieClip(MovieClip(_loc8_.getChildByName("container_mc")).getChildByName(this.FX_STAT)).gotoAndStop("aglUp");
            }
            else
            {
               MovieClip(MovieClip(_loc8_.getChildByName("container_mc")).getChildByName(this.FX_STAT)).gotoAndStop("aglDown");
            }
            this._currentCommonEffects.push(_loc8_);
         }
         this._fxLeftCount = this._currentCommonEffects.length;
         this._currentCommonEffectIndex = 0;
         this.Show();
      }
      
      private function CreateHPCriticalFX(param1:int, param2:int) : MovieClip
      {
         var _loc3_:MovieClip = null;
         _loc3_ = this.CreateFXIN(this.FX_CRITICAL,param1);
         TextField(MovieClip(MovieClip(MovieClip(_loc3_.getChildByName("container_mc")).getChildByName(this.FX_CRITICAL)).getChildByName(this.FX_HP)).getChildByName("hp_value_txt")).text = "- " + String(-param2);
         return _loc3_;
      }
      
      private function CreateHPFX(param1:int, param2:int) : MovieClip
      {
         var _loc3_:String = null;
         var _loc4_:MovieClip = null;
         _loc4_ = this.CreateFXIN(this.FX_HP,param1);
         if(param2 < 0)
         {
            _loc3_ = "- " + String(-param2);
         }
         else
         {
            _loc3_ = "+ " + String(param2);
         }
         TextField(MovieClip(MovieClip(_loc4_.getChildByName("container_mc")).getChildByName(this.FX_HP)).getChildByName("hp_value_txt")).text = _loc3_;
         return _loc4_;
      }
      
      private function CreateMPFX(param1:int, param2:int) : MovieClip
      {
         var _loc3_:String = null;
         var _loc4_:MovieClip = null;
         _loc4_ = this.CreateFXIN(this.FX_MP,param1);
         if(param2 < 0)
         {
            _loc3_ = "- " + String(-param2);
         }
         else
         {
            _loc3_ = "+ " + String(param2);
         }
         TextField(MovieClip(MovieClip(_loc4_.getChildByName("container_mc")).getChildByName(this.FX_MP)).getChildByName("mp_value_txt")).text = _loc3_;
         return _loc4_;
      }
      
      public function ShowNewEffects(param1:Vector.<Effect>, param2:Function = null) : void
      {
         var _loc3_:Function = null;
         this._onCurrentDisplayComplete = param2;
         this._showingState = this.EFFECT_NEW;
         this._currentComplexEffects = param1;
         this._HUDsUpdating = 0;
         this._fxLeftCount = this._currentComplexEffects.length;
         if(this._fxLeftCount <= 0 && this._HUDsUpdating <= 0)
         {
            this._currentComplexEffects = null;
            this._currentCommonEffects = null;
            if(this._onCurrentDisplayComplete != null)
            {
               _loc3_ = this._onCurrentDisplayComplete;
               this._onCurrentDisplayComplete = null;
               _loc3_();
            }
         }
         else
         {
            this._currentComplexEffectIndex = 0;
            this.Show();
         }
      }
      
      public function ShowEffectsGone(param1:Vector.<Effect>, param2:Function = null) : void
      {
         var _loc3_:Effect = null;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:Function = null;
         this._onCurrentDisplayComplete = param2;
         this._showingState = this.EFFECT_GONE;
         this._currentComplexEffects = param1;
         this._fxLeftCount = 0;
         this._HUDsUpdating = 0;
         _loc4_ = new Array();
         _loc5_ = new Array();
         for each(_loc3_ in param1)
         {
            if(_loc3_.isStateEffect)
            {
               if(_loc3_.alienTarget.playerNumber == 1)
               {
                  this._alien1 = _loc3_.alienTarget;
                  _loc4_.push(_loc3_.id);
               }
               else
               {
                  this._alien2 = _loc3_.alienTarget;
                  _loc5_.push(_loc3_.id);
               }
            }
         }
         if(_loc4_.length > 0)
         {
            ++this._HUDsUpdating;
            this._battleHUD.GetEffectsHUD(1).EffectsGone(_loc4_,this.HUDEffectsGoneUpdateFinished);
         }
         if(_loc5_.length > 0)
         {
            ++this._HUDsUpdating;
            this._battleHUD.GetEffectsHUD(2).EffectsGone(_loc5_,this.HUDEffectsGoneUpdateFinished);
         }
         if(this._fxLeftCount <= 0 && this._HUDsUpdating <= 0)
         {
            this._currentComplexEffects = null;
            this._currentCommonEffects = null;
            if(this._onCurrentDisplayComplete != null)
            {
               _loc6_ = this._onCurrentDisplayComplete;
               this._onCurrentDisplayComplete = null;
               _loc6_();
            }
         }
      }
      
      private function HUDEffectsGoneUpdateFinished() : void
      {
         if(this._alien1 != null)
         {
            if(this._alien1.currentStateStr == Alien.ST_IDLE)
            {
               this._alien1.SetState(Alien.ST_IDLE,true);
            }
         }
         if(this._alien2 != null)
         {
            if(this._alien2.currentStateStr == Alien.ST_IDLE)
            {
               this._alien2.SetState(Alien.ST_IDLE,true);
            }
         }
         this.HUDUpdateFinished();
      }
      
      private function HUDUpdateFinished() : void
      {
         var _loc1_:Function = null;
         --this._HUDsUpdating;
         if(this._fxLeftCount <= 0 && this._HUDsUpdating <= 0)
         {
            this._currentComplexEffects = null;
            this._currentCommonEffects = null;
            if(this._onCurrentDisplayComplete != null)
            {
               _loc1_ = this._onCurrentDisplayComplete;
               this._onCurrentDisplayComplete = null;
               _loc1_();
            }
         }
      }
      
      public function ShowEffectsHit(param1:Vector.<Effect>, param2:Function = null) : void
      {
         var _loc3_:Effect = null;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:Boolean = false;
         _loc6_ = false;
         _loc4_ = new Array();
         _loc5_ = new Array();
         this._showingState = this.EFFECT_APPLY;
         this._onCurrentDisplayComplete = param2;
         this._fxLeftCount = 0;
         for each(_loc3_ in param1)
         {
            if(_loc3_.isStateEffect)
            {
               if(_loc3_.id == EffectsFactory.POISON || _loc3_.id == EffectsFactory.BURN || _loc3_.id == EffectsFactory.HP_REGENERATION)
               {
                  if(_loc3_.alienTarget.playerNumber == 1)
                  {
                     _loc4_.push(_loc3_.id);
                  }
                  else
                  {
                     _loc5_.push(_loc3_.id);
                  }
               }
            }
         }
         this._HUDsUpdating = 2;
         if(_loc4_.length > 0)
         {
            _loc6_ = true;
            this._battleHUD.GetEffectsHUD(1).EffectsHitted(_loc4_,this.HUDUpdateFinished);
         }
         else
         {
            --this._HUDsUpdating;
         }
         if(_loc5_.length > 0)
         {
            _loc6_ = true;
            this._battleHUD.GetEffectsHUD(2).EffectsHitted(_loc5_,this.HUDUpdateFinished);
         }
         else
         {
            --this._HUDsUpdating;
         }
         if(!_loc6_)
         {
            if(param2 != null)
            {
               param2();
            }
         }
      }
      
      private function Show() : void
      {
         if(this._showingState == this.EFFECT_COMMON)
         {
            this.ShowCommonEffect();
         }
         else if(this._showingState == this.EFFECT_MAIN_STAT)
         {
            this.ShowMainStatEffect();
         }
         else
         {
            this.ShowComplexEffect();
         }
      }
      
      private function ShowCommonEffect() : void
      {
         var _loc1_:MovieClip = null;
         _loc1_ = this._currentCommonEffects[this._currentCommonEffectIndex];
         LayerFactory.Instance.GetLayer(LayerFactory.GAME).addChild(_loc1_);
         _loc1_.gotoAndPlay("enter");
         this.CheckStatFxOnAlien(_loc1_);
      }
      
      private function ShowMainStatEffect() : void
      {
         var _loc1_:MovieClip = null;
         _loc1_ = this._currentCommonEffects[this._currentCommonEffectIndex];
         LayerFactory.Instance.GetLayer(LayerFactory.GAME).addChild(_loc1_);
         _loc1_.gotoAndPlay("enter");
         this.CheckStatFxOnAlien(_loc1_);
      }
      
      private function CheckStatFxOnAlien(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         var _loc4_:String = null;
         if(MovieClip(param1.getChildByName("container_mc")).getChildByName("stat_mc").visible)
         {
            if(param1.x <= GameContext.GameWidth / 2)
            {
               _loc2_ = 1;
            }
            else
            {
               _loc2_ = 2;
            }
            _loc4_ = MovieClip(MovieClip(param1.getChildByName("container_mc")).getChildByName("stat_mc")).currentLabel;
            switch(_loc4_)
            {
               case "strUp":
                  _loc3_ = EffectsFactory.COURAGE;
                  break;
               case "strDown":
                  _loc3_ = EffectsFactory.BLIND;
                  break;
               case "defUp":
                  _loc3_ = EffectsFactory.HARDNESS;
                  break;
               case "defDown":
                  _loc3_ = EffectsFactory.WEAKENING;
                  break;
               case "aglUp":
                  _loc3_ = EffectsFactory.ADRENALIN;
                  break;
               case "aglDown":
                  _loc3_ = EffectsFactory.BRAKE;
            }
            this.ShowFxOnAlien(_loc2_,_loc3_);
         }
      }
      
      private function ShowComplexEffect() : void
      {
         var _loc1_:Effect = null;
         var _loc2_:MovieClip = null;
         var _loc3_:String = null;
         var _loc4_:Function = null;
         _loc2_ = null;
         while(this._currentComplexEffectIndex < this._currentComplexEffects.length && _loc2_ == null)
         {
            _loc1_ = this._currentComplexEffects[this._currentComplexEffectIndex];
            if(_loc1_.isAnnounceable)
            {
               this.ShowFxOnAlien(_loc1_.alienTarget.playerNumber,_loc1_.id);
               _loc3_ = String(TextLoader.Instance.Texts["Effect_" + _loc1_.id]);
               if(_loc1_.target == Effect.TARGET_ENEMY)
               {
                  if(_loc1_.alienTarget.currentStateStr == Alien.ST_IDLE)
                  {
                     _loc1_.alienTarget.SetState(Alien.ST_IDLE,true);
                  }
                  _loc2_ = this.CreateFXIN(this.FX_NEGATIVE,_loc1_.alienTarget.playerNumber);
                  TextField(MovieClip(MovieClip(_loc2_.getChildByName("container_mc")).getChildByName(this.FX_NEGATIVE)).getChildByName("effectName_txt")).text = _loc3_.toUpperCase();
               }
               else
               {
                  if(_loc1_.id == EffectsFactory.PURIFY)
                  {
                     if(_loc1_.alienTarget.currentStateStr == Alien.ST_IDLE)
                     {
                        _loc1_.alienTarget.SetState(Alien.ST_IDLE,true);
                     }
                  }
                  _loc2_ = this.CreateFXIN(this.FX_POSITIVE,_loc1_.alienTarget.playerNumber);
                  TextField(MovieClip(MovieClip(_loc2_.getChildByName("container_mc")).getChildByName(this.FX_POSITIVE)).getChildByName("effectName_txt")).text = _loc3_.toUpperCase();
               }
            }
            else
            {
               --this._fxLeftCount;
               ++this._currentComplexEffectIndex;
            }
            if(_loc1_.isStateEffect)
            {
               ++this._HUDsUpdating;
               this._battleHUD.GetEffectsHUD(_loc1_.alienTarget.playerNumber).ShowNewEffect(_loc1_.id,this.HUDUpdateFinished);
            }
         }
         if(_loc2_ != null)
         {
            LayerFactory.Instance.GetLayer(LayerFactory.GAME).addChild(_loc2_);
            _loc2_.gotoAndPlay("enter");
         }
         else if(this._fxLeftCount <= 0 && this._HUDsUpdating <= 0)
         {
            this._currentComplexEffects = null;
            this._currentCommonEffects = null;
            if(this._onCurrentDisplayComplete != null)
            {
               _loc4_ = this._onCurrentDisplayComplete;
               this._onCurrentDisplayComplete = null;
               _loc4_();
            }
         }
      }
      
      private function ShowFxOnAlien(param1:int, param2:String) : void
      {
         var _loc3_:MovieClip = null;
         if(param1 == 1)
         {
            _loc3_ = this._P1_fx_on_alien;
         }
         else
         {
            _loc3_ = this._P2_fx_on_alien;
         }
         switch(param2)
         {
            case EffectsFactory.BURN:
               Sfx.PlaySound("BurnFxOnAlienSnd");
            case EffectsFactory.POISON:
               Sfx.PlaySound("PoisonFxOnAlienSnd");
         }
         Sfx.PlaySound("FxOnAlienSnd");
         _loc3_.gotoAndStop("none");
         _loc3_.visible = true;
         _loc3_.gotoAndStop(param2);
      }
      
      private function onShowNextFx(param1:Event) : void
      {
         if(this._showingState == this.EFFECT_COMMON)
         {
            ++this._currentCommonEffectIndex;
            if(this._currentCommonEffectIndex < this._currentCommonEffects.length)
            {
               this.Show();
            }
         }
         else if(this._showingState == this.EFFECT_MAIN_STAT)
         {
            Sfx.PlaySound("FxPositiveNegativeOut");
            ++this._currentCommonEffectIndex;
            if(this._currentCommonEffectIndex < this._currentCommonEffects.length)
            {
               this.Show();
            }
         }
         else
         {
            ++this._currentComplexEffectIndex;
            this.Show();
         }
      }
      
      private function onFxEnd(param1:Event) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:Function = null;
         --this._fxLeftCount;
         _loc2_ = MovieClip(param1.target);
         if(_loc2_.parent != null)
         {
            _loc2_.parent.removeChild(_loc2_);
         }
         if(this._fxLeftCount <= 0 && this._HUDsUpdating <= 0)
         {
            this._currentComplexEffects = null;
            this._currentCommonEffects = null;
            if(this._onCurrentDisplayComplete != null)
            {
               _loc3_ = this._onCurrentDisplayComplete;
               this._onCurrentDisplayComplete = null;
               _loc3_();
            }
         }
      }
      
      public function Destroy() : void
      {
         var _loc1_:MovieClip = null;
         for each(_loc1_ in this._FXPOOL)
         {
            _loc1_.removeEventListener("showNextFx",this.onShowNextFx);
            _loc1_.removeEventListener("fxEnd",this.onFxEnd);
         }
         this._onCurrentDisplayComplete = null;
         this._currentCommonEffects = null;
         this._currentComplexEffects = null;
         this._battleHUD = null;
         this._FXPOOL = null;
         this._P1_fx_on_alien = null;
         this._P2_fx_on_alien = null;
         this._alien1 = null;
         this._alien2 = null;
      }
   }
}

