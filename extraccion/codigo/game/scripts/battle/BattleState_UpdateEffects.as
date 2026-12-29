package battle
{
   import flash.events.Event;
   import players.aliens.Alien;
   import players.aliens.AlienInfo;
   import players.effects.Effect;
   
   public class BattleState_UpdateEffects extends BattleState
   {
      
      private const STATE_CHECK_NEW_EFFECTS:int = 0;
      
      private const STATE_APPLY_NEW_EFFECTS:int = 1;
      
      private const STATE_SHOWING_NEW_EFFECTS:int = 2;
      
      private const STATE_HOLDING:int = 3;
      
      private var _state:int;
      
      private var _alienActive:Alien;
      
      private var _alienEnemy:Alien;
      
      private var _updateEffects:String;
      
      private var _newEffects:Vector.<Effect>;
      
      private var _alienP1Info:AlienInfo;
      
      private var _alienP2Info:AlienInfo;
      
      private var _effectsToShow:Vector.<Effect>;
      
      private var _effectsThatAffected:Vector.<Effect>;
      
      private var _effectsGone:Vector.<Effect>;
      
      private var _holdTime:int;
      
      private var _animationsActive:int;
      
      public function BattleState_UpdateEffects(param1:Battle, param2:String)
      {
         super(param1);
         this._updateEffects = param2;
         this._alienP1Info = new AlienInfo();
         this._alienP2Info = new AlienInfo();
      }
      
      override public function Enter() : void
      {
         this._alienActive = _battle.GetPlayerAlien(_battle.activePlayerNumber);
         this._alienEnemy = _battle.GetEnemyCurrentAlien();
         this._state = this.STATE_CHECK_NEW_EFFECTS;
         if(this._updateEffects == Battle.STATE_UPDATE_EFFECTS_3)
         {
            --_battle.actionsLeft;
         }
         this.GetAliensCurrentStats();
         this._animationsActive = 0;
      }
      
      private function GetAliensCurrentStats() : void
      {
         var _loc1_:Alien = null;
         _loc1_ = _battle.GetPlayerAlien(1);
         this._alienP1Info.alienID = _loc1_.id;
         this._alienP1Info.current_hp = _loc1_.currentHp;
         this._alienP1Info.current_mp = _loc1_.currentMp;
         this._alienP1Info.strength = _loc1_.totalStrength;
         this._alienP1Info.defense = _loc1_.totalDefense;
         this._alienP1Info.agility = _loc1_.totalAgility;
         _loc1_ = _battle.GetPlayerAlien(2);
         this._alienP2Info.alienID = _loc1_.id;
         this._alienP2Info.current_hp = _loc1_.currentHp;
         this._alienP2Info.current_mp = _loc1_.currentMp;
         this._alienP2Info.strength = _loc1_.totalStrength;
         this._alienP2Info.defense = _loc1_.totalDefense;
         this._alienP2Info.agility = _loc1_.totalAgility;
      }
      
      override public function Update(param1:int) : void
      {
         super.Update(param1);
         switch(this._state)
         {
            case this.STATE_CHECK_NEW_EFFECTS:
               this.CheckNewEffects();
               break;
            case this.STATE_HOLDING:
               this._holdTime -= param1;
               if(this._holdTime <= 0)
               {
                  this._state = -1;
                  this.GoToNextState();
               }
         }
      }
      
      private function CheckNewEffects() : void
      {
         var _loc1_:Vector.<Effect> = null;
         var _loc2_:Effect = null;
         this._state = -1;
         _loc1_ = _battle.GetNewEffectsToProcess();
         this._newEffects = new Vector.<Effect>();
         if(_loc1_ != null)
         {
            for each(_loc2_ in _loc1_)
            {
               _loc2_.SetUp(_battle,this._alienActive,this._alienEnemy);
               if(_loc2_.target == Effect.TARGET_ME || _loc2_.target == Effect.TARGET_ENEMY && this._alienEnemy.currentHp > 0)
               {
                  if(_loc2_.DoesEffect())
                  {
                     _loc2_.CalculateEffect();
                     this._newEffects.push(_loc2_);
                  }
               }
            }
         }
         _battle.SetNewEffectsToProcess(null);
         this.ApplyAffects();
      }
      
      private function ApplyAffects() : void
      {
         var _loc1_:Effect = null;
         var _loc2_:Vector.<Effect> = null;
         this._state = this.STATE_APPLY_NEW_EFFECTS;
         this._effectsThatAffected = new Vector.<Effect>();
         if(this._newEffects != null)
         {
            for each(_loc1_ in this._newEffects)
            {
               if(_loc1_.CheckAffect(this._updateEffects))
               {
                  this._effectsThatAffected.push(_loc1_);
               }
            }
         }
         this.CheckEffectsWiped();
         _loc2_ = _battle.GetActiveAlienEffects();
         if(_loc2_ != null)
         {
            for each(_loc1_ in _loc2_)
            {
               if(_loc1_.CheckAffect(this._updateEffects))
               {
                  this._effectsThatAffected.push(_loc1_);
               }
            }
         }
         this.CheckConsumptions();
         this.AddNewEffects();
         this.ShowNewEffects();
      }
      
      private function CheckEffectsWiped() : void
      {
         var _loc1_:Vector.<Effect> = null;
         var _loc2_:Effect = null;
         var _loc3_:* = 0;
         var _loc4_:int = 0;
         this._effectsGone = new Vector.<Effect>();
         _loc1_ = _battle.GetActiveAlienEffects();
         _loc3_ = _loc4_ = _loc1_.length - 1;
         while(_loc3_ >= 0)
         {
            _loc2_ = _loc1_[_loc3_];
            if(_loc2_.wiped)
            {
               _loc1_.splice(_loc3_,1);
               this._effectsGone.push(_loc2_);
            }
            _loc3_--;
         }
         _loc1_ = _battle.GetEnemyAlienEffects();
         _loc3_ = _loc4_ = _loc1_.length - 1;
         while(_loc3_ >= 0)
         {
            _loc2_ = _loc1_[_loc3_];
            if(_loc2_.wiped)
            {
               _loc1_.splice(_loc3_,1);
               this._effectsGone.push(_loc2_);
            }
            _loc3_--;
         }
      }
      
      private function CheckConsumptions() : void
      {
         var _loc1_:Vector.<Effect> = null;
         var _loc2_:Effect = null;
         var _loc3_:* = 0;
         var _loc4_:int = 0;
         _loc1_ = _battle.GetActiveAlienEffects();
         _loc3_ = _loc4_ = _loc1_.length - 1;
         while(_loc3_ >= 0)
         {
            _loc2_ = _loc1_[_loc3_];
            _loc2_.CheckConsumption(this._updateEffects);
            if(_loc2_.hits <= 0)
            {
               _loc1_.splice(_loc3_,1);
               this._effectsGone.push(_loc2_);
            }
            _loc3_--;
         }
      }
      
      private function AddNewEffects() : void
      {
         var _loc1_:Vector.<Effect> = null;
         var _loc2_:Effect = null;
         if(this._newEffects.length > 0)
         {
            for each(_loc2_ in this._newEffects)
            {
               if(!_loc2_.inmediateConsumption)
               {
                  if(_loc2_.target == Effect.TARGET_ME)
                  {
                     _loc1_ = _battle.GetActiveAlienEffects();
                  }
                  else
                  {
                     _loc1_ = _battle.GetEnemyAlienEffects();
                  }
                  _loc1_.push(_loc2_);
               }
            }
         }
      }
      
      private function ShowNewEffects() : void
      {
         var _loc1_:Effect = null;
         this._state = this.STATE_SHOWING_NEW_EFFECTS;
         this._effectsToShow = new Vector.<Effect>();
         if(this._newEffects != null && this._newEffects.length > 0)
         {
            for each(_loc1_ in this._newEffects)
            {
               if(_loc1_.CheckShow())
               {
                  this._effectsToShow.push(_loc1_);
               }
            }
         }
         if(this._effectsToShow.length > 0)
         {
            _battle.battleHUD.effectsDisplayer.ShowNewEffects(this._effectsToShow,this.ShowEffectsThatAffected);
         }
         else
         {
            this.ShowEffectsThatAffected();
         }
      }
      
      private function ShowEffectsThatAffected() : void
      {
         if(this._effectsThatAffected.length > 0)
         {
            _battle.battleHUD.effectsDisplayer.ShowEffectsHit(this._effectsThatAffected,this.CheckPrimaryStatsChanges);
         }
         else
         {
            this.CheckPrimaryStatsChanges();
         }
      }
      
      private function CheckPrimaryStatsChanges() : void
      {
         var _loc1_:AlienInfo = null;
         if(this._alienActive.playerNumber == 1)
         {
            _loc1_ = this._alienP1Info;
         }
         else
         {
            _loc1_ = this._alienP2Info;
         }
         this._animationsActive = 1;
         if(_loc1_.current_hp > this._alienActive.currentHp)
         {
            ++this._animationsActive;
            this._alienActive.SetState(Alien.ST_HIT_ALTER);
            this._alienActive.view.addEventListener("hitEnd",this.onPoisonHitEnd);
            if(this._alienActive.currentHp <= 0)
            {
               _battle.battleHUD.GetEffectsHUD(this._alienActive.playerNumber).Reset();
               ++this._animationsActive;
               this._alienActive.view.addEventListener("killEnd",this.onDefeatedAlienEnd);
            }
         }
         _battle.battleHUD.PrimaryStatsChange(this._alienP1Info,this._alienP2Info,this.PrimaryStatsUpdateComplete);
      }
      
      private function onPoisonHitEnd(param1:Event) : void
      {
         --this._animationsActive;
         this._alienActive.view.removeEventListener("hitEnd",this.onPoisonHitEnd);
         if(this._animationsActive <= 0)
         {
            this.ShowEffectsGone();
         }
      }
      
      private function onDefeatedAlienEnd(param1:Event) : void
      {
         --this._animationsActive;
         this._alienActive.view.removeEventListener("killEnd",this.onDefeatedAlienEnd);
         if(this._animationsActive <= 0)
         {
            if(this.EnemiesLeft())
            {
               this.ShowEffectsGone();
            }
            else
            {
               _battle.BattleIsOver();
            }
         }
      }
      
      private function EnemiesLeft() : Boolean
      {
         var _loc2_:Vector.<Alien> = null;
         var _loc3_:int = 0;
         var _loc1_:Boolean = false;
         if(_battle.activePlayerNumber == 1)
         {
            _loc2_ = _battle.GetPlayerAliens(2);
         }
         else
         {
            _loc2_ = _battle.GetPlayerAliens(1);
         }
         _loc3_ = 0;
         while(_loc3_ < _loc2_.length && !_loc1_)
         {
            if(_loc2_[_loc3_].currentHp > 0)
            {
               _loc1_ = true;
            }
            else
            {
               _loc3_++;
            }
         }
         return _loc1_;
      }
      
      private function PrimaryStatsUpdateComplete() : void
      {
         --this._animationsActive;
         if(this._animationsActive <= 0)
         {
            this.ShowEffectsGone();
         }
      }
      
      private function ShowEffectsGone() : void
      {
         var _loc1_:Effect = null;
         var _loc2_:Vector.<Effect> = null;
         _loc2_ = new Vector.<Effect>();
         for each(_loc1_ in this._effectsGone)
         {
            if(_loc1_.alienTarget.currentHp >= 0)
            {
               _loc2_.push(_loc1_);
            }
         }
         this._effectsGone = _loc2_;
         if(this._effectsGone.length > 0)
         {
            _battle.battleHUD.effectsDisplayer.ShowEffectsGone(this._effectsGone,this.CheckSecondaryStatsChanges);
         }
         else
         {
            this.CheckSecondaryStatsChanges();
         }
      }
      
      private function CheckSecondaryStatsChanges() : void
      {
         this._animationsActive = 1;
         _battle.battleHUD.SecondaryStatsChange(this._alienP1Info,this._alienP2Info,this.SecondaryStatsUpdateComplete);
      }
      
      private function SecondaryStatsUpdateComplete(param1:Boolean = true) : void
      {
         --this._animationsActive;
         if(this._animationsActive <= 0)
         {
            if(!param1)
            {
               this.GoToNextState();
            }
            else
            {
               this._state = this.STATE_HOLDING;
               this._holdTime = 1000;
            }
         }
      }
      
      private function GoToNextState() : void
      {
         _battle.battleHUD.SetStatsVisibility(1,false);
         _battle.battleHUD.SetStatsVisibility(2,false);
         switch(this._updateEffects)
         {
            case Battle.STATE_UPDATE_EFFECTS_1:
               _battle.SetState(Battle.STATE_UPDATE_EFFECTS_2);
               break;
            case Battle.STATE_UPDATE_EFFECTS_2:
               _battle.SetState(Battle.STATE_ACTION_MENU);
               break;
            case Battle.STATE_UPDATE_EFFECTS_3:
               if(_battle.actionsLeft > 0)
               {
                  if(_battle.GetEnemyCurrentAlien().currentHp > 0)
                  {
                     _battle.SetState(Battle.STATE_UPDATE_EFFECTS_2);
                  }
                  else
                  {
                     _battle.SetState(Battle.STATE_UPDATE_EFFECTS_4);
                  }
               }
               else
               {
                  _battle.SetState(Battle.STATE_UPDATE_EFFECTS_4);
               }
               break;
            case Battle.STATE_UPDATE_EFFECTS_4:
               _battle.SetState(Battle.STATE_END_TURN);
         }
      }
      
      override public function Destroy() : void
      {
         if(this._alienActive != null)
         {
            this._alienActive.view.removeEventListener("hitEnd",this.onPoisonHitEnd);
            this._alienActive.view.removeEventListener("killEnd",this.onDefeatedAlienEnd);
         }
         _battle = null;
         this._newEffects = null;
         this._effectsToShow = null;
         this._effectsThatAffected = null;
         this._effectsGone = null;
         this._alienActive = null;
         this._alienEnemy = null;
         this._alienP1Info = null;
         this._alienP2Info = null;
      }
   }
}

