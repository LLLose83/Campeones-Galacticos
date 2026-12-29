package battle
{
   import flash.events.Event;
   import players.aliens.Alien;
   import players.aliens.AlienInfo;
   import players.skills.Skill;
   
   public class BattleState_Attack extends BattleState
   {
      
      private const ATTACK_PRESENTATION:int = 0;
      
      private const ATTACK:int = 1;
      
      private const ATTACK_HIT:int = 2;
      
      private const ATTACK_ENDED:int = 3;
      
      private var _attacker:Alien;
      
      private var _victim:Alien;
      
      private var _skill:Skill;
      
      private var _state:int;
      
      private var _damage:int;
      
      private var _animationsActive:int;
      
      private var _alienP1Info:AlienInfo;
      
      private var _alienP2Info:AlienInfo;
      
      private var _statsUpdating:int;
      
      private var _holdbackTime:int;
      
      public function BattleState_Attack(param1:Battle)
      {
         super(param1);
         this._alienP1Info = new AlienInfo();
         this._alienP2Info = new AlienInfo();
      }
      
      override public function Enter() : void
      {
         this._attacker = _battle.GetPlayerAlien(_battle.activePlayerNumber);
         this._victim = _battle.GetEnemyCurrentAlien();
         this._skill = _battle.skillUsed;
         this._state = this.ATTACK_PRESENTATION;
         this._animationsActive = 0;
         this.GetAliensCurrentStats();
      }
      
      private function GetAliensCurrentStats() : void
      {
         var _loc1_:Alien = null;
         _loc1_ = _battle.GetPlayerAlien(1);
         this._alienP1Info.alienID = _loc1_.id;
         this._alienP1Info.hp = _loc1_.currentHp;
         this._alienP1Info.mp = _loc1_.currentMp;
         _loc1_ = _battle.GetPlayerAlien(2);
         this._alienP2Info.alienID = _loc1_.id;
         this._alienP2Info.hp = _loc1_.currentHp;
         this._alienP2Info.mp = _loc1_.currentMp;
      }
      
      override public function Update(param1:int) : void
      {
         switch(this._state)
         {
            case this.ATTACK_PRESENTATION:
               this.PresentAttack();
               break;
            case this.ATTACK_ENDED:
               this._holdbackTime -= param1;
               if(this._holdbackTime <= 0)
               {
                  this._state = -1;
                  if(this.EnemiesLeft())
                  {
                     _battle.SetState(Battle.STATE_UPDATE_EFFECTS_3);
                  }
                  else
                  {
                     _battle.BattleIsOver();
                  }
               }
         }
      }
      
      private function PresentAttack() : void
      {
         this._state = -1;
         _battle.battleHUD.skillDisplayer.ShowSkill(this._skill.type,_battle.activePlayerNumber,_battle.GetPlayerAlien(_battle.activePlayerNumber).id,this._skill.name,this.onPresentationComplete);
      }
      
      private function onPresentationComplete() : void
      {
         this.Attack();
      }
      
      private function Attack() : void
      {
         this._state = this.ATTACK;
         ++this._animationsActive;
         this._attacker.view.addEventListener("attackEnd",this.onAttackAnimationEnd);
         this._attacker.view.addEventListener("attackImpact",this.onAttackImpact);
         this.UpdateMP();
         this._attacker.ShowAttack(this._skill.skillNumber);
      }
      
      private function onAttackImpact(param1:Event) : void
      {
         this._attacker.view.removeEventListener("attackImpact",this.onAttackImpact);
         this.CalculateDamage();
      }
      
      private function ShowHit(param1:int, param2:Boolean) : void
      {
         this._victim.currentHp += param1;
         ++this._animationsActive;
         _battle.battleHUD.effectsDisplayer.ShowAttackHit(this._victim.playerNumber,param1,param2,this.onMessageEnd);
         ++this._animationsActive;
         this._victim.SetState(Alien.ST_HIT);
         this._victim.view.addEventListener("hitEnd",this.onHitAnimationEnded);
         if(this._victim.currentHp <= 0)
         {
            _battle.battleHUD.GetEffectsHUD(this._victim.playerNumber).Reset();
            ++this._animationsActive;
            this._victim.view.addEventListener("killEnd",this.onKillAnimationEnd);
         }
         this.UpdateHP();
      }
      
      private function UpdateHP() : void
      {
         ++this._animationsActive;
         if(_battle.activePlayerNumber == 1)
         {
            _battle.battleHUD.AnimateHPBar(2,this.StatUpdateFinished);
         }
         else
         {
            _battle.battleHUD.AnimateHPBar(1,this.StatUpdateFinished);
         }
      }
      
      private function UpdateMP() : void
      {
         if(this._skill.mp_cost > 0)
         {
            ++this._animationsActive;
            if(_battle.activePlayerNumber == 1)
            {
               _battle.battleHUD.AnimateMPBar(1,this.StatUpdateFinished);
            }
            else
            {
               _battle.battleHUD.AnimateMPBar(2,this.StatUpdateFinished);
            }
         }
      }
      
      private function StatUpdateFinished() : void
      {
         --this._animationsActive;
         this.CheckAttackEnd();
      }
      
      private function onMessageEnd() : void
      {
         --this._animationsActive;
         this.CheckAttackEnd();
      }
      
      private function ShowMiss() : void
      {
         ++this._animationsActive;
         _battle.battleHUD.effectsDisplayer.ShowAttackDodged(this._victim.playerNumber,this.onMessageEnd);
         ++this._animationsActive;
         this._victim.SetState(Alien.ST_DODGE);
         this._victim.view.addEventListener("missEnd",this.onMissAnimationEnd);
      }
      
      private function onAttackAnimationEnd(param1:Event) : void
      {
         --this._animationsActive;
         this._attacker.view.removeEventListener("attackEnd",this.onAttackAnimationEnd);
         this.CheckAttackEnd();
      }
      
      private function onHitAnimationEnded(param1:Event) : void
      {
         --this._animationsActive;
         this._victim.view.removeEventListener("hitEnd",this.onHitAnimationEnded);
         this.CheckAttackEnd();
      }
      
      private function onMissAnimationEnd(param1:Event) : void
      {
         --this._animationsActive;
         this._victim.view.removeEventListener("missEnd",this.onMissAnimationEnd);
         this.CheckAttackEnd();
      }
      
      private function onKillAnimationEnd(param1:Event) : void
      {
         --this._animationsActive;
         this._victim.view.removeEventListener("killEnd",this.onKillAnimationEnd);
         this.CheckAttackEnd();
      }
      
      private function CheckAttackEnd() : void
      {
         if(this._animationsActive == 0)
         {
            this.HoldState();
         }
      }
      
      private function HoldState() : void
      {
         this._holdbackTime = 200;
         this._state = this.ATTACK_ENDED;
      }
      
      private function CalculateDamage() : void
      {
         var _loc1_:Boolean = false;
         if(this.AttackLanded())
         {
            _battle.SetNewEffectsToProcess(this._skill.GenerateEffects());
            this._damage = this._attacker.totalStrength * ((1 + (this._attacker.level - 1) * 0.1) / this._victim.totalDefense) * this._skill.power;
            _loc1_ = this.AttackCritical();
            if(_loc1_)
            {
               this._damage = this._damage * Number(JasonConfigLoader.Instance.data.general.critical_multiplier) + int(JasonConfigLoader.Instance.data.general.critical_base_damage);
            }
            this._damage *= (100 - this._victim.damageReduction) / 100;
            if(this._damage <= 0)
            {
               this._damage = 1;
            }
            this.ShowHit(-this._damage,_loc1_);
         }
         else
         {
            this.ShowMiss();
         }
      }
      
      private function AttackLanded() : Boolean
      {
         var _loc1_:Number = NaN;
         _loc1_ = (this._victim.totalAgility - this._attacker.totalAgility) / 2 / 100;
         if(_loc1_ < 0)
         {
            _loc1_ = 0;
         }
         _loc1_ += Number(JasonConfigLoader.Instance.data.general.evasion_base_chance);
         if(_loc1_ > Number(JasonConfigLoader.Instance.data.general.evasion_max_chance))
         {
            _loc1_ = Number(JasonConfigLoader.Instance.data.general.evasion_max_chance);
         }
         return Math.random() > _loc1_;
      }
      
      private function AttackCritical() : Boolean
      {
         var _loc1_:Number = NaN;
         _loc1_ = (this._attacker.totalAgility - this._victim.totalAgility) / 2 / 100;
         if(_loc1_ < 0)
         {
            _loc1_ = 0;
         }
         _loc1_ += Number(JasonConfigLoader.Instance.data.general.critical_base_chance);
         if(_loc1_ > Number(JasonConfigLoader.Instance.data.general.critical_max_chance))
         {
            _loc1_ = Number(JasonConfigLoader.Instance.data.general.critical_max_chance);
         }
         return Math.random() < _loc1_;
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
      
      override public function Destroy() : void
      {
         if(this._attacker != null)
         {
            this._attacker.view.removeEventListener("attackImpact",this.onAttackImpact);
            this._attacker.view.removeEventListener("attackEnd",this.onAttackAnimationEnd);
         }
         if(this._victim != null)
         {
            this._victim.view.removeEventListener("hitEnd",this.onHitAnimationEnded);
            this._victim.view.removeEventListener("missEnd",this.onMissAnimationEnd);
            this._victim.view.removeEventListener("killEnd",this.onKillAnimationEnd);
         }
         _battle = null;
         this._attacker = null;
         this._victim = null;
         this._alienP1Info = null;
         this._alienP2Info = null;
         this._skill = null;
      }
   }
}

