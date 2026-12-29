package players.aliens
{
   import flash.display.MovieClip;
   import flash.utils.Dictionary;
   import players.effects.Effect;
   import players.skills.BonusStats;
   import players.skills.Skill;
   
   public class Alien
   {
      
      public static const ST_IDLE:String = "idle";
      
      public static const ST_DEFENSE:String = "defense";
      
      public static const ST_ATTACK:String = "attack";
      
      public static const ST_HIT:String = "hit";
      
      public static const ST_HIT_ALTER:String = "hit_alter";
      
      public static const ST_ENTER:String = "enter";
      
      public static const ST_DODGE:String = "dodge";
      
      public static const ST_EXIT:String = "exit";
      
      public static const ST_DEFEATED:String = "defeated";
      
      private var _playerNumber:int;
      
      private var _view:MovieClip;
      
      private var _states:Dictionary;
      
      private var _currentState:AlienState;
      
      private var _currentStateStr:String;
      
      private var _alienInfo:AlienInfo;
      
      private var _alienBonusStats:BonusStats;
      
      private var _skills:Vector.<Skill>;
      
      private var _previousStateStr:String;
      
      private var _attackUsedNumber:int;
      
      private var _currentEffects:Vector.<Effect>;
      
      public function Alien(param1:int, param2:AlienInfo)
      {
         super();
         this._playerNumber = param1;
         this._alienInfo = param2;
         this.InitializeAlien();
         this.SetState(ST_IDLE);
      }
      
      private function InitializeAlien() : void
      {
         var _loc1_:Class = null;
         _loc1_ = ExternalLoader.Instance.GetClass("players.aliens.AlienView","aliens/" + this._alienInfo.alienID.toLowerCase() + ".swf");
         if(this._playerNumber == 1)
         {
            this._view = new _loc1_(GameManager.Instance.player.watchID);
         }
         else
         {
            this._view = new _loc1_(GameManager.Instance.battleGame.getAIWatchId());
         }
         this._alienBonusStats = new BonusStats();
         this._currentEffects = new Vector.<Effect>();
         this.InitializeAlienSkills();
      }
      
      private function InitializeAlienSkills() : void
      {
         var _loc1_:Object = null;
         var _loc4_:Skill = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         this._skills = new Vector.<Skill>();
         for each(_loc1_ in this._alienInfo.alienData.skills)
         {
            if(int(_loc1_.level) <= this._alienInfo.lvl)
            {
               _loc4_ = new Skill(_loc1_,this._alienInfo.alienID);
               if(_loc4_.type == Skill.ATTACK)
               {
                  _loc2_++;
                  _loc4_.skillNumber = _loc2_;
               }
               else
               {
                  _loc3_++;
                  _loc4_.skillNumber = _loc3_;
               }
               this._skills.push(_loc4_);
            }
         }
         this.CreateStates();
      }
      
      private function CreateStates() : void
      {
         this._states = new Dictionary();
         this._states[ST_ENTER] = new AlienState_Enter(this);
         this._states[ST_IDLE] = new AlienState_Idle(this);
         this._states[ST_DEFENSE] = new AlienState_Defense(this);
         this._states[ST_ATTACK] = new AlienState_Attack(this);
         this._states[ST_HIT] = new AlienState_Hit(this);
         this._states[ST_HIT_ALTER] = new AlienState_Hit_Alter(this);
         this._states[ST_DODGE] = new AlienState_Dodge(this);
         this._states[ST_DEFEATED] = new AlienState_Defeated(this);
         this._states[ST_EXIT] = new AlienState_Exit(this);
      }
      
      private function DestroyStates() : void
      {
         var _loc1_:Object = null;
         for each(_loc1_ in this._states)
         {
            AlienState(_loc1_).Destroy();
         }
         this._states = null;
      }
      
      public function SetState(param1:String, param2:Boolean = false) : void
      {
         var _loc3_:AlienState = null;
         _loc3_ = this._states[param1];
         if(_loc3_ != this._currentState || param2)
         {
            if(this._currentState != null)
            {
               this._currentState.Leave();
            }
            this._previousStateStr = this._currentStateStr;
            this._currentState = _loc3_;
            this._currentStateStr = param1;
            _loc3_.Enter();
         }
      }
      
      public function Update(param1:int) : void
      {
         this._currentState.Update(param1);
      }
      
      public function get id() : String
      {
         return this._alienInfo.alienID;
      }
      
      public function get xp() : int
      {
         return this._alienInfo.xp;
      }
      
      public function get level() : int
      {
         return this._alienInfo.lvl;
      }
      
      public function get hp() : int
      {
         return this._alienInfo.hp;
      }
      
      public function get currentHp() : int
      {
         return this._alienInfo.current_hp;
      }
      
      public function get mp() : int
      {
         return this._alienInfo.mp;
      }
      
      public function get currentMp() : int
      {
         return this._alienInfo.current_mp;
      }
      
      public function get baseStrength() : int
      {
         return this._alienInfo.totalStr;
      }
      
      public function get baseDefense() : int
      {
         return this._alienInfo.totalDef;
      }
      
      public function get baseAgility() : int
      {
         return this._alienInfo.totalAgl;
      }
      
      public function get bonusStrength() : int
      {
         return this._alienBonusStats.strength;
      }
      
      public function get bonusDefense() : int
      {
         return this._alienBonusStats.defense;
      }
      
      public function get bonusAgility() : int
      {
         return this._alienBonusStats.agility;
      }
      
      public function get damageReduction() : int
      {
         return this._alienBonusStats.damageReduction;
      }
      
      public function get totalStrength() : int
      {
         var _loc1_:int = 0;
         _loc1_ = this._alienInfo.totalStr + this._alienBonusStats.strength;
         if(_loc1_ <= 0)
         {
            _loc1_ = 1;
         }
         return _loc1_;
      }
      
      public function get totalDefense() : int
      {
         var _loc1_:int = 0;
         _loc1_ = this._alienInfo.totalDef + this._alienBonusStats.defense;
         if(_loc1_ <= 0)
         {
            _loc1_ = 1;
         }
         return _loc1_;
      }
      
      public function get totalAgility() : int
      {
         var _loc1_:int = 0;
         _loc1_ = this._alienInfo.totalAgl + this._alienBonusStats.agility;
         if(_loc1_ <= 0)
         {
            _loc1_ = 1;
         }
         return _loc1_;
      }
      
      public function get view() : MovieClip
      {
         return this._view;
      }
      
      public function get playerNumber() : int
      {
         return this._playerNumber;
      }
      
      public function get currentStateStr() : String
      {
         return this._currentStateStr;
      }
      
      public function get skills() : Vector.<Skill>
      {
         return this._skills;
      }
      
      public function SearchSkillsByType(param1:int, param2:int = 2147483647) : Vector.<Skill>
      {
         var _loc3_:Vector.<Skill> = null;
         var _loc4_:Skill = null;
         _loc3_ = new Vector.<Skill>();
         for each(_loc4_ in this._skills)
         {
            if(_loc4_.type == param1 && _loc4_.mp_cost <= param2)
            {
               _loc3_.push(_loc4_);
            }
         }
         return _loc3_;
      }
      
      public function set currentHp(param1:int) : void
      {
         if(param1 < 0)
         {
            param1 = 0;
         }
         if(param1 > this.hp)
         {
            param1 = this.hp;
         }
         this._alienInfo.current_hp = param1;
      }
      
      public function set currentMp(param1:int) : void
      {
         if(param1 < 0)
         {
            param1 = 0;
         }
         if(param1 > this.mp)
         {
            param1 = this.mp;
         }
         this._alienInfo.current_mp = param1;
      }
      
      public function set bonusStrength(param1:int) : void
      {
         this._alienBonusStats.strength = param1;
      }
      
      public function set bonusDefense(param1:int) : void
      {
         this._alienBonusStats.defense = param1;
      }
      
      public function set bonusAgility(param1:int) : void
      {
         this._alienBonusStats.agility = param1;
      }
      
      public function set damageReduction(param1:int) : void
      {
         this._alienBonusStats.damageReduction = param1;
      }
      
      public function get previousStateStr() : String
      {
         return this._previousStateStr;
      }
      
      public function get attackUsedNumber() : int
      {
         return this._attackUsedNumber;
      }
      
      public function get currentEffects() : Vector.<Effect>
      {
         return this._currentEffects;
      }
      
      public function get name() : String
      {
         return this._alienInfo.name;
      }
      
      public function get alienInfo() : AlienInfo
      {
         return this._alienInfo;
      }
      
      public function set alienInfo(param1:AlienInfo) : void
      {
         this._alienInfo = param1;
      }
      
      public function ShowAttack(param1:int) : void
      {
         this._attackUsedNumber = param1;
         this.SetState(Alien.ST_ATTACK);
      }
      
      public function SearchEffect(param1:String) : Boolean
      {
         var _loc2_:Boolean = false;
         var _loc3_:int = 0;
         _loc3_ = 0;
         _loc2_ = true;
         while(_loc3_ < this._currentEffects.length && _loc2_)
         {
            if(this._currentEffects[_loc3_].id == param1)
            {
               _loc2_ = false;
            }
            else
            {
               _loc3_++;
            }
         }
         return !_loc2_;
      }
      
      public function isAffectedByEnemyStateEffect() : Boolean
      {
         var _loc1_:Boolean = false;
         var _loc2_:int = 0;
         _loc2_ = 0;
         _loc1_ = true;
         while(_loc2_ < this._currentEffects.length && _loc1_)
         {
            if(this._currentEffects[_loc2_].target == Effect.TARGET_ENEMY && this._currentEffects[_loc2_].isStateEffect)
            {
               _loc1_ = false;
            }
            else
            {
               _loc2_++;
            }
         }
         return !_loc1_;
      }
      
      public function Destroy() : void
      {
         var _loc1_:Skill = null;
         var _loc2_:Effect = null;
         this.DestroyStates();
         if(this._view.parent != null)
         {
            this._view.parent.removeChild(this._view);
         }
         this._view = null;
         this._currentState = null;
         this._currentStateStr = null;
         this._alienInfo = null;
         this._alienBonusStats = null;
         this._previousStateStr = null;
         for each(_loc1_ in this._skills)
         {
            _loc1_.Destroy();
         }
         this._skills = null;
         for each(_loc2_ in this._currentEffects)
         {
            _loc2_.Destroy();
         }
         this._currentEffects = null;
      }
      
      public function PlayHitSound() : void
      {
         if(String(this.alienInfo.alienData.hitsoundinfo.soundid) != "")
         {
            Sfx.PlaySound(String(this.alienInfo.alienData.hitsoundinfo.soundid),true,Number(this.alienInfo.alienData.hitsoundinfo.volume));
         }
      }
   }
}

